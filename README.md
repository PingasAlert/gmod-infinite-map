# GMod Infinite Map

This is [PingasAlert’s independently maintained fork](https://github.com/PingasAlert/gmod-infinite-map) of [meetric1’s original InfMap](https://github.com/meetric1/gmod-infinite-map). It keeps the Sandbox map, vehicle support and existing Lua interfaces. The fork includes AI-assisted changes.

### Overview

This Garry's Mod addon includes `gm_infmap`, a map that wraps players and objects between chunks to simulate a continuous world. It was inspired by `gm_infiniteflatgrass` from Gravity Hull.

### Documentation

See the [map setup and Lua API](docs.md), [LuaJIT and in-game regression tests](tests/README.md), [x86 and x64 results](tests/results.md) and [InfMap2 compatibility review](tests/infmap2.md).

**Existing worlds** can keep their previous planet positions, radii and types by setting `infmap_legacy_planets 1` on the server before loading the map. The new default uses distinct coordinate pairs and allows all nine planet types.

### Features
* Generally less buggy
* Generally better addon support
* Ability to see over 2 billion hammer units in real time
* ACF Support
* WAC & some LFS Support
* Simphys car support
* Basic terrain including a ocean / lake system
* Ability to "Go to space"
* Procedural Planets
* Water / Lake System
* An attempt to revive the Spacebuild gamemode

### Stuff I am NOT doing:
* Trees (On main terrain)
* Editable Terrain
* Higher poly terrain
* Support for every addon, there WILL be conflictions!
* NPC and Nextbot support
* Hammer editor support
* Perfect particle detours
* Optimizations reguarding large amounts of spawned objects, this is source internal and performance wont be great
* Planets bigger than 1 chunk

### How It Works
The map isnt actually infinite, its impossible to go past the source bounds, so the entirety of the play space in the map is occupied in the same location. A hook is used to determine which props should and should not collide, and all entities are given perceived visual offsets per entity depending on which chunk (or cell) they are in, giving the illusion the map is presumably infinite (You cant do anything physical past the source boundery, but you can render things past it). The original Gravity Hull addon used this same method with "Cells" (But I call them chunks)

## For better addon support this mod currently detours the following functions:
### SERVER:
* Entity:GetPos
* Entity:WorldSpaceCenter
* Entity:WorldSpaceAABB
* Entity:SetPos
* Entity:LocalToWorld
* Entity:WorldToLocal
* Entity:EyePos
* Entity:NearestPoint
* Entity:GetAttachment
* Entity:GetBonePosition
* Entity:SetEntity
* Entity:Spawn (for constraints)

* PhysObj:GetPos
* PhysObj:SetPos
* PhysObj:ApplyForceOffset
* PhysObj:LocalToWorld
* PhysObj:WorldToLocal
* PhysObj:CalculateForceOffset
* PhysObj:CalculateVelocityOffset
* PhysObj:GetVelocityAtPoint
* PhysObj:SetMaterial (I dont want to have to explain why this is detoured)

* Vehicle:SetPos

* CTakeDamageInfo:GetDamagePosition

* Player:GetShootPos

* NextBot:GetRangeSquaredTo
* NextBot:GetRangeTo

* CLuaLocomotion:Approach
* CLuaLocomotion:FaceTowards

* util.IsInWorld
* util.TraceLine
* util.TraceHull
* util.TraceEntity
* util.BlastDamage

* ents.FindInBox
* ents.FindInSphere
* ents.FindInCone

* gmsave.ShouldSaveEntity

* ParticleEffect

* WireLib.clampPos	(unclamp wiremod and starfall setpos functions)
* SF.clampPos

* Explosions
* Bullets
* PlayerCanPickupWeapon
* PlayerCanPickupItem
* GravGunPickupAllowed

### CLIENT
* Entity:GetPos
* Entity:SetPos
* Entity:LocalToWorld
* Entity:WorldToLocal
* Entity:WorldSpaceCenter
* Entity:WorldSpaceAABB
* Entity:SetRenderBounds
* Entity:GetBonePosition

* PhysObj:SetPos

* util.TraceLine
* util.TraceHull
* util.TraceEntity

* ents.FindInBox
* ents.FindInSphere
* ents.FindInCone

* Bullets
