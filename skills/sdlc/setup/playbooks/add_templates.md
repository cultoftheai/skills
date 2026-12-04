# Add the templates

State: `templates to add`. The input is the missing templates and folders of SKILL.md step 3, and the mode.

## Steps

1. **Offer** - List the missing templates and folders. With `reset`, also list each template that exists. Ask yes or no. On no, the templates are declined: go to SKILL.md step 6.
2. **Copy templates** - Copy the templates of every skill next to this one, and of `retro` in the `misc` plugin when it is installed, the files in `<skill>/assets/templates/`, into `.sdlc/templates/`. Find the `retro` folder as the harness names it when the skill loads, or in the installed plugin `misc`. When `misc` is not installed, say that `retro` uses its own template. When a template already exists, list it and ask whether to keep it or override it.
3. **Make folders** - Create the `specs.path`, `specs.archive_path` and `work.path` folders. When `work.path` is under `.sdlc/`, add it without the `.sdlc/` part and with a trailing `/` to `.sdlc/.gitignore`, unless that line is there. When it is outside `.sdlc/`, say to add it to the gitignore by hand. Go to SKILL.md step 6.

## Output

- `.sdlc/templates/`, the folders and `.sdlc/.gitignore`, and for the report: each template as added, kept or overridden, or the templates as declined.
