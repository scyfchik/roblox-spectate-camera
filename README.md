# Spectate Camera

Client-side player cycling, target loss recovery and camera restoration.

## Usage

LocalScript: `local view = require(script.Parent.Spectate).new(function(player) return player:GetAttribute("Spectatable") == true end)`; connect buttons to `view:Start()`, `view:Advance(1)`, `view:Advance(-1)` and `view:Stop()`. Server defines the eligibility attribute.

## Scope

Camera controller only; no UI or round service. Client-side filtering is presentation, not an access-control boundary. On a dead local character, the caller should restore normal camera on respawn.

## Studio checks

Test two eligible players, wrapping, death, disconnect, zero eligible targets and manual stop.

## Source

Adapted from The Last Shift: `src/client/Controllers/SpectateController.lua`. Standalone extraction/refactoring and examples prepared with AI assistance. Review before publishing; no license assigned. Studio runtime validation is pending.
