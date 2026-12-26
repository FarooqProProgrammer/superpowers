# Agent swarm

**Intent:** one coordinator (boss) runs the other agents and owns the result.
**Approaches:** (1) a coordinator agent run as the main session plus worker subagents, chosen: stable feature, ships in the plugin. (2) Agent teams: experimental, needs an environment variable, plugins cannot define a team. (3) A skill only: the main session keeps all its own tools, so no real boss.
**Constraints:** the coordinator does not edit code; one writer at a time on the same files; spec and plan before code.
**Update:** UI work starts with an original mockup based on 3 real references, approved by the human before implementation.
