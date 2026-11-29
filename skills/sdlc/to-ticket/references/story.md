# Issue bodies

## Story or epic

Is there more than one outcome that is worth shipping alone? Two outcomes are separate when either one can be released without the other and still help someone. No: write one story. Yes: write an epic with one story for each outcome.

## Story

Fill in the template at `templates.story`. If that file does not exist, use `assets/templates/story.md` and say so in the report.

At most about 30 lines. Use the project's own terms from the request and the code. Every acceptance criterion is behaviour that someone can observe without reading the code.

- Test each criterion: could someone who did not write the story say if it holds? If not, rewrite it.

## Epic

Fill in the template at `templates.epic`. If that file does not exist, use `assets/templates/epic.md` and say so in the report.

An epic has no acceptance criteria of its own. Each story under it gets only a title, its problem and its outcome. Its own `to-ticket` run adds the rest.
