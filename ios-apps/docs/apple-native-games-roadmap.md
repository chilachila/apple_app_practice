# Apple-Native Games Roadmap

**Status:** Deferred — pending Godot/Unity comparison results

## Why Consider Native Games?

Apple-native games using SpriteKit/SceneKit/RealityKit have one unique advantage:
**full access to CoreAI and mlx-swift** without bridging overhead. This means:

- On-device LLM can power game AI (NPCs, dynamic content, procedural generation)
- Foundation Models (iOS 26+) available directly via Swift
- No C#/GDScript reimplementation of AI features
- Tighter platform integration (Game Center, SharePlay, iMessage)

## Framework Assessment

| Framework | Status | Best For |
|---|---|---|
| **SpriteKit** | Stable, maintained | 2D games, particle effects |
| **SceneKit** | Poorly maintained, limited updates | Simple 3D (not recommended for new projects) |
| **RealityKit** | Actively developed, visionOS focus | AR experiences, visionOS apps |

## Decision Criteria

After the Godot/Unity comparison (see `games-shared/comparison-report-template.md`):

1. If both external engines have poor Apple AI bridging → consider native for AI-heavy games
2. If game complexity stays 2D → SpriteKit is a viable option
3. If 3D is required → external engine is better (SceneKit is too limited)
4. If visionOS expansion is planned → RealityKit becomes relevant

## Next Steps

- [ ] Complete Godot/Unity comparison
- [ ] Evaluate AI bridging results from both engines
- [ ] Decide if NativeGameKit should be developed further or archived
