# Apple AI Bridging Research: GDExtension to Swift

## Overview

This document explores the feasibility of bridging Godot's GDExtension system with Apple's native AI frameworks (CoreAI/Foundation Models) via Swift interop.

## Approach Options

### Option 1: GDExtension via C/C++ Bridge to Swift

**Path:** GDScript -> GDExtension (C++) -> Swift/ObjC Bridge -> CoreAI

- GDExtension is Godot 4's native extension system (replaces GDNative)
- Write a C++ GDExtension that calls Swift functions through ObjC bridging headers
- Swift code interfaces with CoreML, Foundation Models, mlx-swift

**Pros:**
- Full access to all Apple frameworks
- Native performance
- Can share CoreAI Swift package code from ios-apps/

**Cons:**
- Complex build pipeline (GDExtension + Swift + ObjC interop)
- Maintenance burden on bridging layer
- GDExtension API changes between Godot versions

### Option 2: HTTP/IPC to Companion Swift Process

**Path:** GDScript -> HTTP/WebSocket -> Swift companion app -> CoreAI

- Godot game communicates with a local Swift service via localhost HTTP
- Swift service wraps CoreAI functionality

**Pros:**
- Clean separation of concerns
- Easier to develop and debug independently
- No GDExtension compilation needed

**Cons:**
- Latency overhead
- Requires running two processes
- App Store review concerns (inter-process communication)

### Option 3: Shared JSON Level Format + Offline AI

**Path:** AI processes levels offline -> JSON -> Godot reads at runtime

- Use CoreAI to generate hints, level descriptions, or difficulty ratings
- Store results in JSON alongside level data
- Godot reads pre-computed AI output at runtime

**Pros:**
- Zero runtime bridging needed
- Works on all platforms
- Simplest to implement

**Cons:**
- No real-time AI interaction
- AI features limited to pre-computed data

## Recommendation

**Start with Option 3** for Phase 2. It validates the concept with minimal risk.
**Explore Option 1** for Phase 4+ if real-time AI features are needed in-game.

Option 2 is not recommended for App Store distribution due to review complications.

## Status

- [ ] Validate Option 3 with hint generation
- [ ] Prototype GDExtension C++ bridge (if Option 1 pursued)
- [ ] Test Foundation Models availability detection from GDExtension

## References

- [GDExtension documentation](https://docs.godotengine.org/en/stable/tutorials/scripting/gdextension/index.html)
- [Swift-C++ Interop](https://www.swift.org/documentation/cxx-interop/)
- [Apple Foundation Models](https://developer.apple.com/documentation/foundationmodels)
