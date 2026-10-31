# Set attributes before Parent, and WaitForChild inside new models

**What happened:** clients saw new instances before the server had set their attributes, and big
models arrived before their children, so client scripts read nil and broke.

**Rule:** set every property and attribute before `Parent`. On the client, `WaitForChild` the
parts you need inside a newly added model. With streaming, parts can also leave and come back,
so react to `DescendantAdded` instead of reading once.
