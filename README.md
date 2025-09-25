````markdown
# 🗑️ GitHub Open Issues Deletion Script

This Bash script permanently **deletes all open issues** from a specified GitHub repository using the **GitHub GraphQL API**.  
⚠️ **Warning:** Once deleted, issues **cannot be recovered**.

---

## ✨ Features
- Uses the GitHub GraphQL API with pagination (fetches up to 100 issues per page).
- Logs progress for every deletion attempt.
- Displays a final count of successfully deleted issues.

---

## 🛠️ Requirements
- **GitHub Personal Access Token**  
  - Must include `repo` and `issues` permissions.
- `bash`, `curl`, and `jq` installed on your system.
- Sufficient permissions to delete issues in the target repository.

---

## 🔑 Create a GitHub Token
1. Go to **GitHub → Settings → Developer settings → Personal Access Tokens**.
2. Click **Generate new token**.
3. Select the required scopes (`repo`, `issues`) and generate the token.
4. Store the token securely.

---

## ⚙️ Usage

### 1. Set the Token
Export your token as an environment variable:
```bash
export GITHUB_TOKEN="YOUR_PERSONAL_ACCESS_TOKEN"
````

### 2. Run the Script

Execute the script:

```bash
./delete_issues.sh
```

### 3. Provide the Repository

When prompted, enter the repository in the format:

```
username/repo
```

Example:

```
octocat/Hello-World
```

---

## 🔄 How It Works

1. The script queries open issues from the specified repository.
2. Each issue is deleted one by one.
3. The process continues until all open issues are removed.
4. A final summary displays the total number of deleted issues.

---

## ⚠️ Important Notes

* **Irreversible Action:** Deleted issues cannot be recovered.
* **Permissions:** Ensure you have the correct rights to delete issues in the repository.
* **Rate Limits:** Be aware of GitHub API rate limits. If exceeded, wait and retry.

---

## 🧩 Troubleshooting

* **`GITHUB_TOKEN` not set:**
  Ensure you exported the token correctly:

  ```bash
  export GITHUB_TOKEN="YOUR_PERSONAL_ACCESS_TOKEN"
  ```
* **`jq` not installed:**
  Install `jq` using your package manager (e.g., `sudo apt install jq`).
* **API Rate Limit Exceeded:**
  Wait before retrying or double-check token permissions.


```
```
