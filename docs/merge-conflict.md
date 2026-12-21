# Git Merge Conflict Demonstration

## Objective
Demonstrate and resolve a Git merge conflict.

## Cause
Two feature branches modified the same README title differently.

## Conflict
Git could not automatically merge the two changes.

## Resolution
The conflict was resolved manually by editing README.md,
removing Git conflict markers and selecting the final title.

## Commands Used

git fetch origin
git merge origin/main
git add README.md
git commit -m "Resolve README merge conflict"
git push origin feature/readme-branding

## Result
The conflict was successfully resolved and the updated
pull request was merged into the main branch.
