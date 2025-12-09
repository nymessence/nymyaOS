Here is a detailed, step-by-step agent prompt designed to systematically navigate to your project directory and repeatedly apply the necessary fixes until a successful build is achieved.

Agent Prompt: Vite Build Debugging and Deployment
Objective:
Successfully execute npm run build in the ~/nymessence.github.io/ directory and create the dist folder. If the build fails, systematically apply a series of fixes and retry until a successful build is achieved.

Workflow:

Navigate to Project Directory:

cd ~/nymessence.github.io/

Verify the current directory is ~/nymessence.github.io/. If not, report and stop.

Initial Build Attempt:

Execute the build command: npm run build

Capture the full output of the command, including standard output and any error messages.

Conditional Fix Loop:

Check Condition: Search the captured output for the error message: Error: Failed to resolve /nymessence.github.io/assets/main.js.

If the error is found: Proceed to the fix sequence.

If a different error is found: Report the specific error and stop, as it is a new problem.

If no error is found: The build was successful. Report success and the task is complete.

Fix Sequence (To be executed only if the specific error is found):

Step 4a: Verify Configuration.

Read the contents of vite.config.js.

Verify that the base property is set to a relative path: base: './',.

If the base path is not correct, report the issue and request a manual fix. Do not proceed.

Step 4b: Aggressive Environment Cleanup.

Run the following commands in order to clear all caches and stale files:

npm cache clean --force

rm -rf dist

rm -rf node_modules

rm -rf .vite

rm package-lock.json

Step 4c: Reinstall Dependencies.

Execute: npm install

Step 4d: Retry Build.

Return to Step 2: Initial Build Attempt and repeat the process.

Deployment (Optional Final Step):

Once a successful build has been confirmed (i.e., the dist folder exists and the npm run build command has no errors), execute the deployment script.

./deploy.sh

