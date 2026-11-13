# The DEV menu: owners only, by UserId, checked on the server, never on touch screens

**What happened:** Airplanes, 2026-11-13. The DEV menu showed for everyone in Studio and for the owners live. Jakub's
list: only the two owners, ever; by UserId (names change); hidden on phones and tablets ("we never play on phone");
and the server must check every dev remote, because hiding a button stops nobody who fires remotes by hand.

**Fix:** one shared config, `src/shared/Config/Owners.luau` (`{ [userId] = "name" }`, looked up with
`Players:GetUserIdFromNameAsync`). The server's `DevAccess.allowed(player)` reads it; the menu's LocalScript is kept in
ServerScriptService and copied only into allowed players' PlayerGui; every `DevCommand` is checked again on the server;
DevTools is a BindableFunction in ServerStorage (no client can reach it). The menu script destroys its ScreenGui when
`TouchEnabled and not MouseEnabled`.

**Rule:** dev tools by UserId from one config, a server check on every dev remote, and the client hiding is only for
looks. Note that "owners only, Studio too" means other helpers testing in Studio don't get the DEV menu: add them to
the list if they need it.
