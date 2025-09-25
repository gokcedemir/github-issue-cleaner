#!/bin/bash

# Check if GITHUB_TOKEN is set
if [ -z "$GITHUB_TOKEN" ]; then
  echo "Error: GITHUB_TOKEN environment variable is not set."
  exit 1
fi

# Prompt user for repository if not set
if [ -z "$REPO" ]; then
  read -p "Enter the repository (username/repo): " REPO
fi

cursor=null
hasNextPage=true
deletedCount=0

echo "Starting to delete open issues in repository: $REPO"

# Function to make GraphQL queries
make_graphql_request() {
  local query=$1
  curl -s -H "Authorization: bearer $GITHUB_TOKEN" \
       -H "Content-Type: application/json" \
       -X POST -d "$query" https://api.github.com/graphql
}

# Loop through the pages and delete issues
while [ "$hasNextPage" = true ]; do
  if [ "$cursor" = null ]; then
    query='{
      "query": "query { search(query: \"repo:'$REPO' is:issue is:open\", type: ISSUE, first: 100) { nodes { ... on Issue { id number title } } pageInfo { hasNextPage endCursor } } }"
    }'
  else
    query='{
      "query": "query { search(query: \"repo:'$REPO' is:issue is:open\", type: ISSUE, first: 100, after: \"'$cursor'\") { nodes { ... on Issue { id number title } } pageInfo { hasNextPage endCursor } } }"
    }'
  fi

  response=$(make_graphql_request "$query")

  # Debugging: Print the response
  echo "API Response: $response"

  # Extract issue IDs
  issueIds=$(echo "$response" | jq -r '.data.search.nodes[].id // empty')

  if [ -z "$issueIds" ]; then
    echo "No open issues found on this page."
  else
    echo "Found $(echo "$issueIds" | wc -l) issues. Deleting..."
    for issueId in $issueIds; do
      echo "Attempting to delete issue with ID: $issueId"
      
      deleteQuery='{
        "query": "mutation { deleteIssue(input: {issueId: \"'$issueId'\"}) { clientMutationId } }"
      }'
      
      deleteResponse=$(make_graphql_request "$deleteQuery")

      if [[ "$deleteResponse" == *"clientMutationId"* ]]; then
        echo "Successfully deleted issue with ID: $issueId"
        deletedCount=$((deletedCount + 1))
      else
        echo "Failed to delete issue with ID: $issueId. Response: $deleteResponse"
      fi
    done
  fi

  # Check if there are more issues to delete
  hasNextPage=$(echo "$response" | jq -r '.data.search.pageInfo.hasNextPage')
  cursor=$(echo "$response" | jq -r '.data.search.pageInfo.endCursor')
done

echo "Deletion process completed. Total issues deleted: $deletedCount"