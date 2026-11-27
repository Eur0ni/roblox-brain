# MCP: require a shared module by cloning its folder, and listen on remotes to see what a client sends

**What happened:** Tidewright, 2026-11-27. From the MCP's Client side, `require(Shared.Rules:Clone())` failed with
"Requested module experienced an error while loading": the clone has no parent, so Rules' own
`require(script.Parent.Pacts)` found nothing. Separately, the orders phase ended early twice, and nothing on the
server said who pressed Ready.

**Fix:**
- Clone the whole folder: `local shared = game.ReplicatedStorage.Shared:Clone()` then `require(shared.Rules)`.
  Pure modules (rules, maps, configs) then work in the MCP's VM, for example to rebuild the board from one
  `MatchState` event with `Rules.fromWire` and find a move worth clicking.
- RemoteEvents are real Instances shared by every VM: a connection made from the MCP's **Server** side
  (`Remotes.Ready.OnServerEvent:Connect(...)`, kept in `_G` and disconnected after) logs every call a client
  makes, with its arguments and a timestamp. One click on Ready showed exactly one `Ready(true)`.

**Rule:** for modules that require siblings, clone the folder, not the module. To find out what a client really
sends, listen on the remote from the Server side before guessing.
