# Day 2 – Git Like a Team

## Understanding the Git Workflow Script

### 1. What is this assignment about?

This assignment demonstrates a basic Git workflow used by developers when working on a project as a team.

Instead of making every change directly in the `main` branch, developers can create separate feature branches to work on individual tasks.

Once the work is complete, they commit their changes, merge the feature branch into `main`, and delete the feature branch when it is no longer needed.

In this assignment, a Bash script demonstrates this workflow using a temporary Git repository. This allows us to practise Git operations without modifying the actual internship repository.

---

### 2. Understanding the script line by line

#### Step 1: Bash script settings

```bash
#!/usr/bin/env bash
set -euo pipefail
```

**What does it do?**

- `#!/usr/bin/env bash` tells the system to execute the script using Bash.
- `set -e` stops the script when a command fails.
- `set -u` treats the use of an undefined variable as an error.
- `set -o pipefail` makes a pipeline fail if any command in it fails.

**Why do we use it?**

These settings help prevent the script from continuing when something goes wrong.

#### Step 2: Create a temporary directory

```bash
T=$(mktemp -d)
cd "$T"
```

**What does it do?**

- `mktemp -d` creates a temporary directory with a unique name.
- `T=$(...)` stores the directory path in a variable named `T`.
- `cd "$T"` moves into that directory.

**Why do we use it?**

We can practise Git commands in an isolated environment without affecting our actual internship repository.

During my manual practice, the temporary directory was:

```text
/tmp/tmp.EIh2A32Uqt
```

#### Step 3: Initialise a Git repository

```bash
git init -q -b main .
```

**What does it do?**

Initialises a new Git repository in the current directory.

- `git init` creates a Git repository.
- `-q` enables quiet mode.
- `-b main` names the initial branch `main`.
- `.` represents the current directory.

**Why do we use it?**

Git needs a repository to track files and record changes.

#### Step 4: Configure Git identity

```bash
git config user.email "intern@example.com"
git config user.name "Intern"
```

**What does it do?**

Configures the author name and email address used for commits in this temporary repository.

We verified the configuration using:

```bash
git config user.name
git config user.email
```

Output:

```text
Intern
intern@example.com
```

**Why do we use it?**

Git records author information with every commit.

These settings apply only to this temporary repository.

#### Step 5: Create the first file

```bash
echo "# Notes app" > README.md
```

**What does it do?**

Creates a file named `README.md` and writes:

```text
# Notes app
```

**Important:**

- `>` writes content to a file and replaces existing content if the file already exists.
- `>>` appends content to the end of an existing file.

#### Step 6: Stage the file

```bash
git add README.md
```

**What does it do?**

Adds `README.md` to Git's staging area.

**What is staging?**

Staging means selecting the changes that we want to include in the next commit.

We can check staged changes using:

```bash
git status
```

#### Step 7: Create the first commit

```bash
git commit -qm "first commit"
```

**What does it do?**

Creates a commit containing the staged changes.

- `git commit` records the staged changes.
- `-q` suppresses normal output.
- `-m` specifies the commit message.

We verified the commit using:

```bash
git log -1 --oneline
```

Example output from my manual execution:

```text
20d80e8 (HEAD -> main) first commit
```

**Understanding the output:**

- `20d80e8` is the short commit ID.
- `HEAD` indicates the current position in Git history.
- `main` is the branch pointing to this commit.
- `first commit` is the commit message.

A commit is a saved record of changes in Git history.

#### Step 8: Create a feature branch

```bash
git switch -qc feature/health
```

**What does it do?**

Creates a new branch named `feature/health` and switches to it.

- `git switch` changes branches.
- `-c` creates a new branch.
- `-q` suppresses normal output.

We verified it using:

```bash
git branch
```

Output:

```text
* feature/health
  main
```

The `*` indicates the current branch.

**What is a branch?**

A branch is a separate line of development in Git.

**Why do we create a feature branch?**

Developers can work on a feature separately without directly changing the `main` branch.

Here, `feature/health` represents work related to health endpoint notes.

#### Step 9: Add a feature-related change

```bash
echo "GET /health returns ok" >> README.md
```

**What does it do?**

Appends a new line to the existing `README.md` file.

The file now contains:

```text
# Notes app
GET /health returns ok
```

The `>>` operator appends content instead of replacing the existing content.

#### Step 10: Commit the feature change

```bash
git commit -qam "add health endpoint notes"
```

**What does it do?**

Commits the modification to the tracked README file.

- `-q` suppresses normal output.
- `-a` automatically stages modifications to already tracked files.
- `-m` specifies the commit message.

**Important:**

The `-a` option does not automatically include new, untracked files. Those must first be added using `git add`.

We verified the commit using:

```bash
git log -1 --oneline
```

Example output:

```text
cee6e21 (HEAD -> feature/health) add health endpoint notes
```

This confirms that the feature change was committed on `feature/health`, not directly on `main`.

The original `main` branch still points to the first commit.

#### Step 11: Display the branches

```bash
echo "Branches: $(git branch --format='%(refname:short)' | tr '\n' ' ')"
```

**What does it do?**

Displays the names of the branches in the repository.

Breaking it down:

- `git branch` lists branches.
- `--format='%(refname:short)'` displays short branch names.
- `tr '\n' ' '` replaces newline characters with spaces.
- `$(...)` executes a command and inserts its output.
- `echo` prints the final result.

Output:

```text
Branches: feature/health main
```

This confirms that both branches exist.

#### Step 12: Switch back to main

```bash
git switch -q main
```

**What does it do?**

Switches the current branch from `feature/health` to `main`.

We verified it using:

```bash
git branch
```

Output:

```text
  feature/health
* main
```

**Why do we do this?**

We want to merge the completed feature changes into `main`.

The merge command combines changes into the branch we are currently on.

#### Step 13: Merge the feature branch

```bash
git merge -q --no-ff feature/health -m "merge feature/health"
```

**What does it do?**

Merges changes from `feature/health` into the current branch, which is `main`.

- `git merge` combines changes from another branch.
- `-q` suppresses normal output.
- `--no-ff` prevents a fast-forward merge and creates a separate merge commit.
- `-m` specifies the merge commit message.

**What is merging?**

Merging means bringing changes from one branch into another.

**Understanding `--no-ff`:**

A fast-forward merge moves the target branch pointer forward when possible.

Using `--no-ff` creates a separate merge commit, even when a fast-forward merge is possible.

This makes the merge event visible in the Git history.

After this command, the health endpoint notes are part of `main`.

#### Step 14: Count commits on main

```bash
echo "Commits on main: $(git rev-list --count main)"
```

**What does it do?**

Counts the commits reachable from the `main` branch.

Output:

```text
Commits on main: 3
```

**Why three commits?**

1. `first commit` – creates the initial README.
2. `add health endpoint notes` – adds the feature-related change.
3. `merge feature/health` – records the merge into `main`.

#### Step 15: Display the latest commit message

```bash
echo "Last message: $(git log -1 --pretty=%s)"
```

**What does it do?**

Displays the subject of the latest commit.

- `git log` displays commit history.
- `-1` selects the latest commit.
- `--pretty=%s` displays only the commit subject.

Output:

```text
Last message: merge feature/health
```

This confirms that the latest commit is the merge commit.

#### Step 16: Delete the feature branch

```bash
git branch -qd feature/health && echo "Feature branch deleted after merge"
```

**What does it do?**

Deletes the `feature/health` branch after its changes have been merged.

- `git branch -d` safely deletes a branch that Git recognises as merged.
- `-q` suppresses normal output.
- `&&` executes the next command only if the previous command succeeds.
- `echo` prints the confirmation message.

Output:

```text
Feature branch deleted after merge
```

**Important:**

Deleting the feature branch does not delete the changes already merged into `main`.

The commits remain part of the Git history.

#### Step 17: Remove the temporary directory

```bash
rm -rf "$T"
```

**What does it do?**

Removes the temporary directory and everything inside it.

- `rm` removes files and directories.
- `-r` removes directories recursively.
- `-f` forces removal without prompting.

**Why do we use it?**

The temporary practice repository is no longer needed, so the script cleans it up.

In my manual practice, I also verified that the temporary directory was removed successfully.

---

### 3. Understanding the Git workflow

The script follows this sequence:

1. Initialise a temporary Git repository.
2. Create the initial README file.
3. Stage and commit the file.
4. Create a feature branch.
5. Make a feature-related change.
6. Commit the feature change.
7. Switch back to `main`.
8. Merge the feature branch into `main`.
9. Verify the commit history.
10. Delete the feature branch.
11. Remove the temporary repository.

### 4. Understanding the Git commit flow

```text
main
  |
  | first commit
  |
  +----------------------+
                         |
                   feature/health
                         |
                   Add health notes
                         |
                   Feature commit
                         |
                         v
main <------------- Merge commit
                         |
                  Delete feature branch
```

The feature branch allows changes to be developed separately before being merged into `main`.

### 5. Important Git terms

| Term | Meaning |
|---|---|
| Repository | A project tracked by Git |
| Branch | A separate line of development |
| Main | The primary branch of a repository |
| Feature branch | A branch created to develop a particular feature |
| Staging | Selecting changes for the next commit |
| Commit | A saved record of changes |
| HEAD | A reference to the current position in Git history |
| Merge | Combining changes from one branch into another |
| Merge commit | A commit that records the merging of branches |
| Git history | The record of commits in a repository |

### 6. Actual output from my script execution

```text
Branches: feature/health main
Commits on main: 3
Last message: merge feature/health
Feature branch deleted after merge
```

### 7. What I verified during manual execution

I also executed the Git commands individually to understand what each command does.

I verified:

- The initial commit was created on `main`.
- The feature branch was created successfully.
- The health endpoint line was added and committed on `feature/health`.
- Both branches existed before merging.
- The feature branch was merged into `main`.
- The main branch contained three commits after merging.
- The latest commit message was `merge feature/health`.
- The feature branch was deleted successfully.
- Only `main` remained.
- The final README contained both lines:

```text
# Notes app
GET /health returns ok
```

The temporary repository was then removed without affecting my actual internship project.

![notes-output](notes-output_day2.png)

### 8. What I learned

Through this exercise, I understood the basic Git workflow used when working collaboratively:

- A repository stores and tracks project changes.
- A branch allows developers to work on a feature separately.
- Staging selects changes for a commit.
- A commit records changes in Git history.
- A merge brings feature changes into the target branch.
- A merge commit records the integration of the feature.
- A merged feature branch can be safely deleted.
- A temporary repository is useful for practising Git operations without affecting an existing project.

**My key takeaway:**

In a team workflow, developers can work on separate feature branches, commit their changes, and merge completed work into the main branch.

This exercise demonstrates the local Git workflow. A real team workflow may additionally involve pushing branches to GitHub, creating pull requests, reviewing changes, and merging approved pull requests.
