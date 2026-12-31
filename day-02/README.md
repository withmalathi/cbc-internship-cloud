# Day 2: Git Like a Team

**What I built:**

Created a Bash script (`git_flow.sh`) to demonstrate a basic team-based Git workflow using a temporary repository. The script initialises a repository, creates a feature branch, makes and commits a change, merges the feature branch into `main`, and deletes the feature branch after a successful merge.

**What it printed:**

```text
Branches: feature/health main
Commits on main: 3
Last message: merge feature/health
Feature branch deleted after merge
```

**What I learned:**

- How to initialise a Git repository and configure commit author details.
- How to create and switch between branches using `git switch`.
- How to stage and commit changes.
- How to merge a feature branch into `main` using a merge commit.
- How to verify branch names and commit history.
- Why feature branches are useful for keeping development work separate from the main branch.
- How to safely delete a feature branch after its changes have been merged.

The exercise helped me understand the basic Git workflow used to manage changes when working collaboratively on a project.

![output](output_day2.png)