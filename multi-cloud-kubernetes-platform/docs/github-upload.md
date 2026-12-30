# Publish this lab on GitHub

1. Extract the downloaded project ZIP to a folder. Keep the folder structure intact.
2. Open https://github.com/new and make a new repository named `multi-cloud-kubernetes-platform`. Do not initialize it with a README if you plan to upload the provided README.
3. Start with private visibility while you learn and validate the project. Add a repository description: "Terraform AWS EKS, Azure AKS and Google GKE foundations with portable Kubernetes workloads and local CI validation."
4. On the empty repository page, select **uploading an existing file**. Select or drag all contents of the extracted folder into the upload area, including the directories and hidden entries `.github` and `.gitignore`. On macOS, Finder's Command+Shift+. can show hidden files. Preserve the directory paths; `README.md` should be at the repository root.
5. Commit the files. Confirm the repository shows the top-level directories in the README tree and `.github/workflows/ci.yml` exists.
6. Open **Actions**. Verify the workflow "Validate platform lab" runs. If it fails, inspect the actual error and resolve it; do not claim passing results until successful.
7. Practice the local setup and evidence checklist. When you are comfortable sharing the code, review its contents and visibility; the public repository URL can be linked from your portfolio. Never upload account credentials, state, tfvars, kubeconfig, plans or private company files.

No Vercel deployment is required for this infrastructure project. Hosting a source repository is different from creating cloud infrastructure.
