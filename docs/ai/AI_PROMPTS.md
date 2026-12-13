# AI Prompt Log

Used Claude Code throughout the assessment with superpower plugin. Each section represents a separate chat session. Prompts are edited for clarity, and some are combined or left out.

## Session 1 (9 December)

- Read the complete Assessment Brief.pdf in depth. Check every page and image so no requirement is missed. Firstly, analyze it and explain what the company expects from this assessment.
- lets create agents.md with clear project instructions
    - verify the repository name matches the assessment brief. Always check the brief pdf before making assumptions and report the result in chat.
    - Before implementing or modifying Flutter-related code, consult the latest relevant official glutter documentation and any related official package documentation. Verify APIs and recommended practices against the current documentation. Do not download documentation unnecessarily. Refer to it whenever a task depends on Flutter features or package behaviour.
    - before writing any code first give me the implementation plan, all the scenarios, edge cases, an audit and optimization. dont edit anything while planning, wait for my approval. also save every plan in .docs/plans so i can see it later.
    - code is the source of truth, not comments. read the real code and prove it with a test or a run. everything must be production level, code,config, docs, tests all. no quick hacks, no todo later. never say something works without running it. for every technical decision choose what is best for our project's actual requirements and production scenario. Explain the reasoning and trade-offs instead of blindly following conventions.
- audit AGENTS.md for missing instructions and edge cases. Report any issues
- When building features identify whether AGENTS.md needs updates. Tell me why in chat and wait for my confirmation before changing it. Keep project documentation updated with progress and decisions
- Keep AGENTS.md and assessment-specific files and local tooling out of Git where appropriate
- Never add Claude Code attribution to commits. Ask before committing and show me the proposed message. Never merge PRs into main. I'll review and merge manually
- Follow proper Git practices. Research best practices and create one branch per meaningful unit of work
- Start the initial implementation directly on main
- ok do it
- also maintain our ai prompt log locally in a folder. At the beginning mention like done with claude code using the superpowers plugin. Then organize the prompts by chat session number and date
- suggest me the folder location on chat first
- ok
- Sum up this chat so I can start a new one. List what we decided, the facts I gave you, and what's left to do. Skip ideas we threw out

## Session 2 (9 to 10 December)

- whats next
- In implementation plan and document add why we chose particular features and optimizations. Explain the technical reasoning like proper engineering documentation and give codes
- What additional documentation would make this repository feel like a properly engineered project?
- ok add them
- What testing strategy should we use for this app in github actions CI?
- ok
- fix all and adjust the repo security too. yes, protect main so a PR can merge only when the CI checks pass
- Summarize the session so I can continue in a new chat. Include confirmed decisions and remaining tasks. Skip rejected ideas

## Session 3 (10 December)

- What next
- Make a plan
- While implementing review the existing logic and fix any bugs or minor issues you discover
- Now make a todo list then implement all
- Sum up this chat so I can start a new one. List what we decided, the facts I gave you and what's left to do. Skip ideas we threw out

## Session 4 (10 December)

- next
- Make a plan
- Make a todo list and implement it all. Fix any logic issue or minor bug you find along the way

## Session 5 (10 December)

- next
- now make the full plan
- Create a todo list and implement all
- Push the completed changes and open the PR
- Are there any core features still missing? Check whether all the main features from the assessment brief are implemented
- CI should run on pushes to main and on pull requests. It should not run ci for every branch
- review all documentation against the actual code. fix outdated information and remove anything misleading.
- Where did the UX documentation go? Find it and verify that it is included in the local documentation
- Implement the remaining improvements you recommend where they are relevant to the assessment
- Check whether we have covered every other requirement in the assessment brief as well
- Complete all remaining assessment requirements. Do not commit anything yet because I want to review the changes first
- ok now push the changes and open pr
- Sum up this chat so I can start a new one. List what we decided, the facts I gave you, and what's left to do. Skip ideas we threw out

## Session 6 (11 December)

- review the current project status and tell me what should be done next.
- How should we display Bangla content properly? Currently the icon is misleading for switching language.
- assessment mentions the title_bn and body_bn fields. Check how these fields should be used in the application.
- would a language switch be better than an additional Bangla icon? Evaluate the approach against the assessment requirements and existing UI.
- Make the implementation plan first. Switch to a new branch before starting the changes.
- Create a todo list and implement all agreed changes.
- After implementation verify that the new build actually runs on the emulator. Do not assume that a successful build means the UI works.
- the bangla and english buttons need to reflect the selected language correctly. Fix the switching behaviour and make sure the displayed content updates accordingly
- good but the language switch needs a proper animation and transition. need the implementation smooth and optimized. make the plan.
- ok do it
- Publish the branch and open a pr

## Session 7 (12 December)

- what next?
- before creating the readme, research relevant git repo and analyze their readme structures and presentation styles to determine the best approach for presenting this assessment professionally. review the attached assessment brief and ensure the readme covers all relevant requirements. Include ci workflow screenshots as evidence check the attached image, a Prompt Log section with a direct link or button to open it, and clear documentation links or buttons for easy access. Organize everything with appropriate sections, navigation, screenshots and badges where relevant. Keep the design clean, visually appealing, professional and easy for reviewers to navigate. base everything on the actual project structure and available documentation without inventing features, screenshots, or completed requirements. no edit just tell me in the chat
- now make a plan
- did you add video in the plan?
- now make a todo list then implement all
- now open a pr
- why is ci running for an app build? did you make any application changes that require it? If not, why was the workflow triggered? Investigate the trigger conditions and ensure CI runs only when appropriate, without unnecessary builds
- fix
- open pr

## Session 8 (13 December)

- how can reviewers run the app if the libraries are not set up on their pc?
- add the first time setup steps to the readme and publish an apk on github releases. do both in a new branch
- make a plan to optimize the apk size
- keep the phone and emulator apks separate
- make a plan to optimize the apk size, keep the phone and emulator apks separate
- ok now make todo list then implement it
- open pr
- why does the app still use the default flutter icon? choose the design that looks best for our app
- ok do it. Update the readme too
- open pr
- Sum up this chat so I can start a new one. List what we decided, the facts I gave you, and what's left to do. Skip ideas we threw out.

## Session 9 (13 December)

- the attachments should not open an example page generate sample PDFs that match each notice
- open pr
- can you make the 30 second video? did they mention I need to talk?
- wait, when you open the PDF, that notice is not marked as read?
- what do you think it should be?
- ok do it in this branch

## Session 10 (13 December)

- the demo video opens on youtube when I click it. how can I play it directly inside the github readme instead?
- i have uploaded the video in github issues, now add it to the readme
- the download links in the readme still give the old app version update and opne a pr