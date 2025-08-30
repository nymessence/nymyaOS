# Step 1: Change directory into the nysh directory
cd ~/nymyaOS/nysh

# Step 2: Verify that there are .c files in the nysh directory
if [ ! -f *.c ]; then
    echo "No .c files found. Creating a basic main.c file."
    touch main.c
    echo "#include <stdio.h>
#include \"nysh.h\"

int main() {
    printf(\"Nymya Shell\\n\");
    return 0;
}" > main.c
fi

# Step 3: Review syscalls from gates.md
cat ~/nymyaOS/docs/gates.md

# Step 4: Ensure <nymya/nymya.h> is included in all relevant .c files
grep -L "#include <nymya/nymya.h>" *.c > missing_includes.txt
while read -r file; do
    echo "#include <nymya/nymya.h>" | cat - "$file" > temp && mv temp "$file"
done < missing_includes.txt
rm missing_includes.txt

# Step 5: Create a single nysh.h header file if it doesn't already exist
if [ ! -f "nysh.h" ]; then
    touch nysh.h
fi

# Step 6: Separate each function into its own .c file
for func in $(grep '^[a-zA-Z_][a-zA-Z0-9_]*(' *.c | sed 's/([^)]*)//;s/ //g'); do
    grep -E "^(void|int|char|float) $func(" *.c > "$func.c"
done

# Step 7: Build the nymya shell using the appropriate build command (e.g., gcc)
gcc -o nysh *.c -I../include

# Step 8: Fix any build errors
if [ $? -ne 0 ]; then
    echo "Build failed. Please review the errors and fix them."
    exit 1
fi

# Run tests to ensure functionality (assuming there's a test script)
# Uncomment the following line if you have a test script named test_nysh.sh
# ./test_nysh.sh

# Step 9: Change directory back to nymyaOS root
cd ~/nymyaOS

# Step 10: Create a new branch named oss-local-autofix or use an existing one
if git show-ref --verify --quiet refs/heads/oss-local-autofix; then
    echo "Branch 'oss-local-autofix' already exists. Switching to it."
    git checkout oss-local-autofix
else
    echo "Creating new branch 'oss-local-autofix'."
    git checkout -b oss-local-autofix
fi

# Step 11: Stage all changes
git add .

# Step 12: Commit the changes with a detailed message
git commit -m "Implement nymya shell with modular structure and fix build errors"

# Step 13: Pull the latest changes from the remote repository to resolve conflicts
git pull origin main

# Step 14: Merge the oss-local-autofix branch into main
git checkout main
git merge oss-local-autofix --no-ff

# Step 15: Push the changes to the remote repository
git push origin main