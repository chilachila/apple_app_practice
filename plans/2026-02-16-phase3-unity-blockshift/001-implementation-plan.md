# Phase 3: Unity Block Shift — Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build Block Shift puzzle game in Unity 6 LTS, export to iOS, collect comparison data against Godot

**Architecture:** MonoBehaviour components for game objects, singleton GameManagers, C# events, JSON level loading, ScriptableObjects for level data, same 4-milestone approach as Godot

**Tech Stack:** Unity 6 LTS, C#, iOS export via Unity Build System, xcrun simctl, Xcode

**Design Reference:** `plans/2026-02-16-phase2-godot-blockshift-design.md` (same game design)

**Godot Implementation Reference:** `godot-games/BlockShift/` (use as feature reference)

**Comparison Report:** `games-shared/comparison-report-template.md` (fill Unity columns)

---

## Prerequisites

**PREREQUISITE: Unity must be installed before starting any tasks.**

**Step 1: Install Unity Hub**
```bash
# Download Unity Hub from unityhub://
# Or: brew install --cask unity-hub
brew install --cask unity-hub
```

**Step 2: Install Unity 6 LTS**
```bash
# Via Unity Hub:
# 1. Open Unity Hub
# 2. Installs → Add → Unity 6 (6000.0.xx LTS)
# 3. Add modules: iOS Build Support, Xcode (pre-installed)
# 4. Install (~3GB)
```

**Step 3: Verify Unity CLI**
```bash
# Unity Editor path after install:
/Applications/Unity/Hub/Editor/6000.0.*/Unity.app/Contents/MacOS/Unity
# Add to PATH or use full path in commands
```

**Step 4: iOS Export Templates**
```bash
# Unity iOS builds require Xcode (already installed)
# No separate templates needed — Unity creates Xcode project directly
```

**Verify all prerequisites before starting:**
```bash
/Applications/Unity/Hub/Editor/6000.0.*/Unity.app/Contents/MacOS/Unity -version
xcode-select -p
xcrun simctl list devices | grep "iPhone 16 " | head -3
```

---

## Milestone 1: Vertical Slice (One Playable Level)

**Goal:** Same as Godot Milestone 1 — complete level_001 playable, win detection working

### Task 1: Create Unity Project

**Files:**
- Create: `unity-games/BlockShift/` (Unity project)

**Step 1: Create Unity project via CLI**
```bash
# Get Unity Editor path
UNITY_PATH=$(ls -d /Applications/Unity/Hub/Editor/6000.0.*/Unity.app/Contents/MacOS/Unity | tail -1)

# Create new project
"$UNITY_PATH" -createProject "$(pwd)/unity-games/BlockShift" \
    -projectName "BlockShift" \
    -quit
```

**Step 2: Configure iOS target**
```bash
# Open project and configure in editor, or use CLI:
"$UNITY_PATH" -projectPath "$(pwd)/unity-games/BlockShift" \
    -buildTarget iOS \
    -quit
```

**Step 3: Set up .gitignore for Unity**

Create `unity-games/BlockShift/.gitignore`:
```
/[Ll]ibrary/
/[Tt]emp/
/[Oo]bj/
/[Bb]uild/
/[Bb]uilds/
/[Ll]ogs/
/[Uu]ser[Ss]ettings/
*.pidb.meta
*.pdb.meta
*.mdb.meta
.DS_Store
*.asmdef.meta
Packages/packages-lock.json
```

**Step 4: Set minimum iOS version in PlayerSettings**
- Edit → Project Settings → Player → iOS
- Target minimum iOS version: 18.0
- Bundle Identifier: com.apppractice.blockshift
- Product Name: BlockShift

**Step 5: Commit**
```bash
git add unity-games/BlockShift/
git commit -m "feat(unity): create Unity 6 project for BlockShift"
```

---

### Task 2: Set Up Project Structure

**Files:**
- Create: `unity-games/BlockShift/Assets/Scripts/` (all C# scripts)
- Create: `unity-games/BlockShift/Assets/Scenes/`
- Create: `unity-games/BlockShift/Assets/Audio/`
- Create: `unity-games/BlockShift/Assets/Levels/` (symlink or copy from games-shared)

**Step 1: Create folder structure**

In Unity Editor (or via Bash):
```bash
mkdir -p unity-games/BlockShift/Assets/Scripts/{Core,UI,Audio,Data}
mkdir -p unity-games/BlockShift/Assets/Scenes
mkdir -p unity-games/BlockShift/Assets/Audio
mkdir -p unity-games/BlockShift/Assets/Levels
mkdir -p unity-games/BlockShift/Assets/Resources
```

**Step 2: Copy level JSON files**
```bash
cp games-shared/levels/level_001.json unity-games/BlockShift/Assets/Levels/
cp games-shared/levels/level_002.json unity-games/BlockShift/Assets/Levels/
cp games-shared/levels/level_003.json unity-games/BlockShift/Assets/Levels/
```

**Step 3: Copy audio assets**
```bash
cp godot-games/BlockShift/assets/audio/*.ogg unity-games/BlockShift/Assets/Audio/
# Unity supports .ogg — no conversion needed
```

**Step 4: Commit**
```bash
git add unity-games/BlockShift/Assets/
git commit -m "feat(unity): set up project folder structure and copy shared assets"
```

---

### Task 3: Implement LevelData ScriptableObject

**Files:**
- Create: `unity-games/BlockShift/Assets/Scripts/Data/LevelData.cs`
- Create: `unity-games/BlockShift/Assets/Scripts/Data/LevelLoader.cs`

**Step 1: Create LevelData class**

Create `Assets/Scripts/Data/LevelData.cs`:
```csharp
using System.Collections.Generic;
using UnityEngine;

[System.Serializable]
public class BlockData
{
    public string id;
    public string color;
    public int[] position;  // [col, row]
}

[System.Serializable]
public class TargetData
{
    public string id;
    public int[] position;  // [col, row]
}

[System.Serializable]
public class LevelJson
{
    public int schema_version;
    public int id;
    public string name;
    public int[] grid_size;   // [cols, rows]
    public List<BlockData> blocks;
    public List<TargetData> target;
    public int par_moves;
    public float? time_limit_seconds;
}
```

**Step 2: Create LevelLoader**

Create `Assets/Scripts/Data/LevelLoader.cs`:
```csharp
using UnityEngine;

public static class LevelLoader
{
    public static LevelJson LoadLevel(int levelId)
    {
        string path = $"Levels/level_{levelId:D3}";
        TextAsset jsonAsset = Resources.Load<TextAsset>(path);
        if (jsonAsset == null)
        {
            Debug.LogError($"Level not found: {path}");
            return null;
        }
        LevelJson data = JsonUtility.FromJson<LevelJson>(jsonAsset.text);
        if (data.schema_version != 1)
        {
            Debug.LogError($"Unknown schema version: {data.schema_version}");
            return null;
        }
        return data;
    }
}
```

**Note:** Level JSON files must be in `Assets/Resources/Levels/` for Resources.Load() to work.
Move them: `mv unity-games/BlockShift/Assets/Levels/ unity-games/BlockShift/Assets/Resources/Levels/`

**Step 3: Write unit tests**

Create `Assets/Tests/LevelLoaderTests.cs` (requires Unity Test Framework):
```csharp
using NUnit.Framework;

public class LevelLoaderTests
{
    [Test]
    public void LoadLevel_ValidLevel_ReturnsLevelData()
    {
        var level = LevelLoader.LoadLevel(1);
        Assert.IsNotNull(level);
        Assert.AreEqual(1, level.schema_version);
        Assert.IsTrue(level.blocks.Count > 0);
    }

    [Test]
    public void LoadLevel_InvalidId_ReturnsNull()
    {
        var level = LevelLoader.LoadLevel(999);
        Assert.IsNull(level);
    }
}
```

**Step 4: Commit**
```bash
git add unity-games/BlockShift/Assets/Scripts/Data/
git commit -m "feat(unity): add LevelData types and LevelLoader from JSON"
```

---

### Task 4: Implement GameManager Singleton

**Files:**
- Create: `unity-games/BlockShift/Assets/Scripts/Core/GameManager.cs`

**Step 1: Implement GameManager**

Create `Assets/Scripts/Core/GameManager.cs`:
```csharp
using System.Collections.Generic;
using UnityEngine;

public class GameManager : MonoBehaviour
{
    public static GameManager Instance { get; private set; }

    public enum GameState { Playing, Paused, Win }

    public GameState State { get; private set; } = GameState.Playing;
    public LevelJson CurrentLevel { get; private set; }
    public int CurrentLevelId { get; private set; }
    public int MoveCount { get; private set; }
    public float ElapsedTime { get; private set; }

    // Events
    public event System.Action<int> OnMoveMade;
    public event System.Action OnLevelComplete;

    private void Awake()
    {
        if (Instance != null && Instance != this)
        {
            Destroy(gameObject);
            return;
        }
        Instance = this;
        DontDestroyOnLoad(gameObject);
    }

    public bool LoadLevel(int levelId)
    {
        var levelData = LevelLoader.LoadLevel(levelId);
        if (levelData == null) return false;
        CurrentLevel = levelData;
        CurrentLevelId = levelId;
        MoveCount = 0;
        ElapsedTime = 0f;
        State = GameState.Playing;
        return true;
    }

    public Vector2Int GetGridSize() =>
        new Vector2Int(CurrentLevel.grid_size[0], CurrentLevel.grid_size[1]);

    public List<BlockData> GetBlocks() => CurrentLevel.blocks;

    public List<TargetData> GetTargets() => CurrentLevel.target;

    public int GetParMoves() => CurrentLevel.par_moves;

    public float GetTimeLimit() =>
        CurrentLevel.time_limit_seconds.HasValue ? CurrentLevel.time_limit_seconds.Value : -1f;

    public void IncrementMoves()
    {
        MoveCount++;
        OnMoveMade?.Invoke(MoveCount);
    }

    public bool CheckWin(Dictionary<string, Vector2Int> blockPositions)
    {
        foreach (var target in CurrentLevel.target)
        {
            var targetPos = new Vector2Int(target.position[0], target.position[1]);
            if (!blockPositions.TryGetValue(target.id, out Vector2Int blockPos) ||
                blockPos != targetPos)
                return false;
        }
        return true;
    }

    public void CompleteLevel()
    {
        State = GameState.Win;
        SaveManager.Instance.SaveLevelResult(CurrentLevelId, MoveCount);
        OnLevelComplete?.Invoke();
    }

    public void SetState(GameState newState) => State = newState;

    private void Update()
    {
        if (State == GameState.Playing)
            ElapsedTime += Time.deltaTime;
    }
}
```

**Step 5: Commit**
```bash
git add unity-games/BlockShift/Assets/Scripts/Core/GameManager.cs
git commit -m "feat(unity): implement GameManager singleton with level and state management"
```

---

### Task 5: Implement Block MonoBehaviour

**Files:**
- Create: `unity-games/BlockShift/Assets/Scripts/Core/Block.cs`

**Step 1: Implement Block**

Create `Assets/Scripts/Core/Block.cs`:
```csharp
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class Block : MonoBehaviour
{
    public enum State { Idle, Sliding }

    public string BlockId { get; private set; }
    public Vector2Int GridPos { get; private set; }
    public State CurrentState { get; private set; } = State.Idle;

    private Image _image;
    private Color _baseColor;
    private const float SlideTime = 0.2f;

    // Event for when slide animation completes
    public event System.Action OnSlideFinished;

    private void Awake()
    {
        _image = GetComponent<Image>();
        if (_image == null)
            _image = gameObject.AddComponent<Image>();
    }

    public void Setup(string blockId, string colorHex, Vector2Int gridPos, float cellSize)
    {
        BlockId = blockId;
        GridPos = gridPos;

        // Parse color
        if (ColorUtility.TryParseHtmlString(colorHex, out Color color))
            _baseColor = color;
        else
        {
            Debug.LogWarning($"Invalid color: {colorHex}");
            _baseColor = Color.gray;
        }
        _image.color = _baseColor;

        var rt = GetComponent<RectTransform>();
        rt.sizeDelta = new Vector2(cellSize - 4, cellSize - 4);
    }

    public void SlideTo(Vector2Int newGridPos, float cellSize)
    {
        GridPos = newGridPos;
        CurrentState = State.Sliding;
        Vector2 targetPos = new Vector2(newGridPos.x * cellSize + cellSize / 2,
                                        -(newGridPos.y * cellSize + cellSize / 2));
        StartCoroutine(SlideCoroutine(targetPos));
    }

    private IEnumerator SlideCoroutine(Vector2 targetAnchoredPos)
    {
        var rt = GetComponent<RectTransform>();
        Vector2 startPos = rt.anchoredPosition;
        float elapsed = 0f;
        while (elapsed < SlideTime)
        {
            elapsed += Time.deltaTime;
            float t = elapsed / SlideTime;
            // Cubic ease out
            t = 1f - Mathf.Pow(1f - t, 3f);
            rt.anchoredPosition = Vector2.Lerp(startPos, targetAnchoredPos, t);
            yield return null;
        }
        rt.anchoredPosition = targetAnchoredPos;
        CurrentState = State.Idle;
        OnSlideFinished?.Invoke();
    }

    public void SetHighlight(bool highlighted)
    {
        _image.color = highlighted ? _baseColor * 1.3f : _baseColor;
    }
}
```

**Step 2: Commit**
```bash
git add unity-games/BlockShift/Assets/Scripts/Core/Block.cs
git commit -m "feat(unity): implement Block MonoBehaviour with coroutine slide animation"
```

---

### Task 6: Implement Grid Manager

**Files:**
- Create: `unity-games/BlockShift/Assets/Scripts/Core/GridManager.cs`

**Step 1: Implement GridManager**

Create `Assets/Scripts/Core/GridManager.cs`:
```csharp
using System.Collections.Generic;
using System.Collections;
using UnityEngine;

public class GridManager : MonoBehaviour
{
    // Events
    public event System.Action OnPuzzleSolved;

    private Dictionary<string, Block> _blocks = new();
    private string[,] _grid;  // [col, row] → block_id or null
    private Vector2Int _gridSize;
    private float _cellSize;
    private RectTransform _gridRect;

    public void Setup(LevelJson levelData)
    {
        _gridRect = GetComponent<RectTransform>();
        _gridSize = new Vector2Int(levelData.grid_size[0], levelData.grid_size[1]);
        _grid = new string[_gridSize.x, _gridSize.y];
        _CalculateCellSize();

        // Draw background cells
        _DrawGrid();

        // Create blocks
        foreach (var blockData in levelData.blocks)
        {
            var blockGO = new GameObject($"Block_{blockData.id}");
            blockGO.transform.SetParent(transform, false);
            var block = blockGO.AddComponent<Block>();
            var pos = new Vector2Int(blockData.position[0], blockData.position[1]);
            block.Setup(blockData.id, blockData.color, pos, _cellSize);
            _PositionBlock(block);
            _blocks[blockData.id] = block;
            _grid[pos.x, pos.y] = blockData.id;
        }
    }

    private void _CalculateCellSize()
    {
        var size = _gridRect.rect.size;
        float cellW = size.x / _gridSize.x;
        float cellH = size.y / _gridSize.y;
        _cellSize = Mathf.Min(cellW, cellH);
    }

    private void _DrawGrid()
    {
        // Draw grid background cells as UI images
        Color cellColor = new Color(0.21f, 0.23f, 0.28f);  // #353B48
        for (int y = 0; y < _gridSize.y; y++)
        {
            for (int x = 0; x < _gridSize.x; x++)
            {
                var cellGO = new GameObject($"Cell_{x}_{y}");
                cellGO.transform.SetParent(transform, false);
                var image = cellGO.AddComponent<UnityEngine.UI.Image>();
                image.color = cellColor;
                var rt = cellGO.GetComponent<RectTransform>();
                rt.sizeDelta = new Vector2(_cellSize - 2, _cellSize - 2);
                rt.anchoredPosition = _GridToWorld(new Vector2Int(x, y));
            }
        }
    }

    private Vector2 _GridToWorld(Vector2Int gridPos)
    {
        return new Vector2(
            gridPos.x * _cellSize + _cellSize / 2,
            -(gridPos.y * _cellSize + _cellSize / 2)
        );
    }

    private void _PositionBlock(Block block)
    {
        var rt = block.GetComponent<RectTransform>();
        rt.anchorMin = rt.anchorMax = new Vector2(0, 1);  // Top-left anchor
        rt.anchoredPosition = _GridToWorld(block.GridPos);
    }

    public Vector2Int WorldToGrid(Vector2 worldPos)
    {
        // Convert world position to grid coords
        var localPos = worldPos - (Vector2)_gridRect.position;
        return new Vector2Int(
            Mathf.FloorToInt(localPos.x / _cellSize),
            Mathf.FloorToInt(-localPos.y / _cellSize)
        );
    }

    public string GetBlockAt(Vector2Int gridPos)
    {
        if (!IsValidCell(gridPos)) return null;
        return _grid[gridPos.x, gridPos.y];
    }

    public bool IsValidCell(Vector2Int pos) =>
        pos.x >= 0 && pos.x < _gridSize.x && pos.y >= 0 && pos.y < _gridSize.y;

    public IEnumerator TryMoveBlock(string blockId, Vector2Int direction)
    {
        if (!_blocks.TryGetValue(blockId, out Block block)) yield break;
        if (block.CurrentState != Block.State.Idle) yield break;

        var newPos = block.GridPos + direction;
        if (!IsValidCell(newPos) || _grid[newPos.x, newPos.y] != null) yield break;

        var oldPos = block.GridPos;
        _grid[oldPos.x, oldPos.y] = null;
        _grid[newPos.x, newPos.y] = blockId;
        block.SlideTo(newPos, _cellSize);

        GameManager.Instance.IncrementMoves();
        AudioManager.Instance.PlaySfx("block_slide");

        // Wait for animation
        bool done = false;
        block.OnSlideFinished += () => done = true;
        yield return new WaitUntil(() => done);

        _CheckWin();
    }

    private void _CheckWin()
    {
        var positions = new Dictionary<string, Vector2Int>();
        foreach (var (id, block) in _blocks)
            positions[id] = block.GridPos;

        if (GameManager.Instance.CheckWin(positions))
            OnPuzzleSolved?.Invoke();
    }

    public Dictionary<string, Block> Blocks => _blocks;
}
```

**Step 2: Commit**
```bash
git add unity-games/BlockShift/Assets/Scripts/Core/GridManager.cs
git commit -m "feat(unity): implement GridManager with grid drawing and block movement"
```

---

### Task 7: Implement AudioManager

**Files:**
- Create: `unity-games/BlockShift/Assets/Scripts/Audio/AudioManager.cs`

**Step 1: Implement AudioManager**

Create `Assets/Scripts/Audio/AudioManager.cs`:
```csharp
using System.Collections.Generic;
using UnityEngine;

public class AudioManager : MonoBehaviour
{
    public static AudioManager Instance { get; private set; }

    private Dictionary<string, AudioClip> _clips = new();
    private AudioSource _source;
    private bool _muted;

    private readonly string[] _sfxNames = {
        "block_slide", "block_invalid", "level_complete", "button_tap"
    };

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
        DontDestroyOnLoad(gameObject);

        _source = gameObject.AddComponent<AudioSource>();
        _LoadSettings();
        _LoadClips();
    }

    private void _LoadClips()
    {
        foreach (var name in _sfxNames)
        {
            var clip = Resources.Load<AudioClip>($"Audio/{name}");
            if (clip != null) _clips[name] = clip;
            else Debug.LogWarning($"Audio clip not found: Audio/{name}");
        }
    }

    private void _LoadSettings()
    {
        _muted = PlayerPrefs.GetInt("audio_mute", 0) == 1;
    }

    public void PlaySfx(string soundName)
    {
        if (_muted) return;
        if (_clips.TryGetValue(soundName, out AudioClip clip))
        {
            _source.PlayOneShot(clip);
        }
        else
        {
            Debug.LogWarning($"Sound not loaded: {soundName}");
        }
    }

    public void SetMute(bool muted)
    {
        _muted = muted;
        PlayerPrefs.SetInt("audio_mute", muted ? 1 : 0);
        PlayerPrefs.Save();
    }

    public bool IsMuted => _muted;
}
```

**Note:** Move audio files to `Assets/Resources/Audio/` for Resources.Load() to work.

**Step 2: Commit**
```bash
git add unity-games/BlockShift/Assets/Scripts/Audio/AudioManager.cs
git commit -m "feat(unity): implement AudioManager singleton with Resources.Load"
```

---

### Task 8: Implement Touch Input

**Files:**
- Create: `unity-games/BlockShift/Assets/Scripts/Core/TouchInputHandler.cs`

**Step 1: Implement TouchInputHandler**

Create `Assets/Scripts/Core/TouchInputHandler.cs`:
```csharp
using System.Collections;
using UnityEngine;
using UnityEngine.EventSystems;

public class TouchInputHandler : MonoBehaviour, IPointerDownHandler, IDragHandler, IPointerUpHandler
{
    private GridManager _grid;
    private Vector2 _touchStart;
    private string _selectedBlockId;
    private bool _isTouching;
    private const float MinSwipeDistance = 30f;

    public event System.Action<string, Vector2Int> OnSwipeDetected;

    public void Setup(GridManager grid) => _grid = grid;

    public void OnPointerDown(PointerEventData eventData)
    {
        if (GameManager.Instance.State != GameManager.GameState.Playing) return;
        _touchStart = eventData.position;
        _isTouching = true;
        var gridPos = _grid.WorldToGrid(eventData.position);
        _selectedBlockId = _grid.GetBlockAt(gridPos);
        if (_selectedBlockId != null && _grid.Blocks.TryGetValue(_selectedBlockId, out var block))
            block.SetHighlight(true);
    }

    public void OnDrag(PointerEventData eventData)
    {
        if (!_isTouching) return;
        var delta = eventData.position - _touchStart;
        if (delta.magnitude >= MinSwipeDistance)
            _EmitSwipe(delta);
    }

    public void OnPointerUp(PointerEventData eventData)
    {
        if (!_isTouching) return;
        var delta = eventData.position - _touchStart;
        if (delta.magnitude >= MinSwipeDistance)
            _EmitSwipe(delta);
        _ClearHighlight();
        _isTouching = false;
        _selectedBlockId = null;
    }

    private void _EmitSwipe(Vector2 delta)
    {
        if (_selectedBlockId == null) return;
        Vector2Int direction;
        if (Mathf.Abs(delta.x) > Mathf.Abs(delta.y))
            direction = delta.x > 0 ? new Vector2Int(1, 0) : new Vector2Int(-1, 0);
        else
            direction = delta.y < 0 ? new Vector2Int(0, 1) : new Vector2Int(0, -1);

        OnSwipeDetected?.Invoke(_selectedBlockId, direction);
        _ClearHighlight();
        _isTouching = false;
        _selectedBlockId = null;
    }

    private void _ClearHighlight()
    {
        if (_selectedBlockId != null && _grid.Blocks.TryGetValue(_selectedBlockId, out var block))
            block.SetHighlight(false);
    }
}
```

**Note:** Y-axis swipe direction convention: Unity screen coords have Y increasing upward, game grid has Y increasing downward, so swipe-down = direction (0, 1).

**Step 2: Commit**
```bash
git add unity-games/BlockShift/Assets/Scripts/Core/TouchInputHandler.cs
git commit -m "feat(unity): implement touch/swipe input with IPointerDownHandler"
```

---

### Task 9: Build Gameplay Scene

**Files:**
- Create: `unity-games/BlockShift/Assets/Scenes/Gameplay.unity`

**Step 1: Create Gameplay scene in Unity Editor**

1. File → New Scene → Empty
2. Save as `Assets/Scenes/Gameplay.unity`
3. Add Canvas (Screen Space - Camera, scales with screen)
4. Add GridManager object as child of Canvas
5. Add GameplayController script (see below)

**Step 2: Create GameplayController**

Create `Assets/Scripts/UI/GameplayController.cs`:
```csharp
using System.Collections;
using UnityEngine;
using UnityEngine.SceneManagement;
using TMPro;

public class GameplayController : MonoBehaviour
{
    [SerializeField] private GridManager _gridManager;
    [SerializeField] private TouchInputHandler _touchInput;
    [SerializeField] private TextMeshProUGUI _levelLabel;
    [SerializeField] private TextMeshProUGUI _moveLabel;
    [SerializeField] private TextMeshProUGUI _parLabel;
    [SerializeField] private GameObject _pauseMenu;

    private void Start()
    {
        _gridManager.Setup(GameManager.Instance.CurrentLevel);
        _touchInput.Setup(_gridManager);

        _gridManager.OnPuzzleSolved += _OnPuzzleSolved;
        _touchInput.OnSwipeDetected += _OnSwipe;
        GameManager.Instance.OnMoveMade += _OnMoveMade;

        _SetupHud();
    }

    private void _SetupHud()
    {
        _levelLabel.text = $"Level {GameManager.Instance.CurrentLevelId}";
        _moveLabel.text = "Moves: 0";
        _parLabel.text = $"Par: {GameManager.Instance.GetParMoves()}";
    }

    private void _OnMoveMade(int count) => _moveLabel.text = $"Moves: {count}";

    private void _OnSwipe(string blockId, Vector2Int direction)
    {
        StartCoroutine(_gridManager.TryMoveBlock(blockId, direction));
    }

    private void _OnPuzzleSolved()
    {
        AudioManager.Instance.PlaySfx("level_complete");
        GameManager.Instance.CompleteLevel();
        StartCoroutine(_TransitionToWin());
    }

    private IEnumerator _TransitionToWin()
    {
        yield return new WaitForSeconds(1f);
        SceneManager.LoadScene("WinScreen");
    }
}
```

**Step 3: Verify Milestone 1 success criteria**
- Load level_001 in editor
- Play in editor: can complete level without crash
- Verify win detection triggers
- Verify move counter increments
- Verify sounds play

**Step 4: Commit**
```bash
git add unity-games/BlockShift/Assets/Scenes/Gameplay.unity unity-games/BlockShift/Assets/Scripts/UI/GameplayController.cs
git commit -m "feat(unity): implement Gameplay scene with grid, input, and HUD"
```

---

## Milestone 2: Full Game Flow

### Task 10: Implement SaveManager

Create `Assets/Scripts/Core/SaveManager.cs`:
```csharp
using UnityEngine;

public class SaveManager : MonoBehaviour
{
    public static SaveManager Instance { get; private set; }

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
        DontDestroyOnLoad(gameObject);
    }

    public void SaveLevelResult(int levelId, int moves)
    {
        if (levelId < 1 || moves <= 0) return;
        string key = $"level_{levelId}_completed";
        PlayerPrefs.SetInt(key, 1);
        string bestKey = $"level_{levelId}_best_moves";
        int current = PlayerPrefs.GetInt(bestKey, int.MaxValue);
        if (moves < current) PlayerPrefs.SetInt(bestKey, moves);
        PlayerPrefs.Save();
    }

    public bool IsLevelCompleted(int levelId) =>
        PlayerPrefs.GetInt($"level_{levelId}_completed", 0) == 1;

    public int GetBestMoves(int levelId) =>
        IsLevelCompleted(levelId) ? PlayerPrefs.GetInt($"level_{levelId}_best_moves", -1) : -1;
}
```

### Task 11: Implement TitleScreen

Create `Assets/Scenes/TitleScreen.unity` and `Assets/Scripts/UI/TitleScreenController.cs`:
```csharp
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

public class TitleScreenController : MonoBehaviour
{
    [SerializeField] private Button _playButton;

    private void Start()
    {
        _playButton.onClick.AddListener(_OnPlayPressed);
    }

    private void _OnPlayPressed()
    {
        AudioManager.Instance.PlaySfx("button_tap");
        SceneManager.LoadScene("LevelSelect");
    }
}
```

### Task 12: Implement LevelSelect

Create `Assets/Scenes/LevelSelect.unity` and `Assets/Scripts/UI/LevelSelectController.cs`:
```csharp
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using TMPro;

public class LevelSelectController : MonoBehaviour
{
    [SerializeField] private Transform _buttonContainer;
    [SerializeField] private Button _levelButtonPrefab;
    [SerializeField] private Button _backButton;

    private void Start()
    {
        _backButton.onClick.AddListener(() => SceneManager.LoadScene("TitleScreen"));
        _PopulateLevels();
    }

    private void _PopulateLevels()
    {
        for (int i = 1; i <= 3; i++)
        {
            int levelId = i;
            var btn = Instantiate(_levelButtonPrefab, _buttonContainer);
            var label = btn.GetComponentInChildren<TextMeshProUGUI>();
            label.text = $"Level {levelId}";
            if (SaveManager.Instance.IsLevelCompleted(levelId))
            {
                int best = SaveManager.Instance.GetBestMoves(levelId);
                label.text += $"\n✓ Best: {best}";
            }
            btn.onClick.AddListener(() => {
                if (GameManager.Instance.LoadLevel(levelId))
                    SceneManager.LoadScene("Gameplay");
            });
        }
    }
}
```

### Task 13: Implement WinScreen

Create `Assets/Scenes/WinScreen.unity` and `Assets/Scripts/UI/WinScreenController.cs`:
```csharp
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using TMPro;

public class WinScreenController : MonoBehaviour
{
    [SerializeField] private TextMeshProUGUI _levelLabel;
    [SerializeField] private TextMeshProUGUI _movesLabel;
    [SerializeField] private TextMeshProUGUI _parLabel;
    [SerializeField] private Button _nextButton;
    [SerializeField] private Button _menuButton;

    private void Start()
    {
        var gm = GameManager.Instance;
        _levelLabel.text = $"Level {gm.CurrentLevelId} Complete!";
        _movesLabel.text = $"Moves: {gm.MoveCount}";
        _parLabel.text = $"Par: {gm.GetParMoves()}";
        if (gm.MoveCount <= gm.GetParMoves())
            _movesLabel.text += " ⭐";

        _nextButton.onClick.AddListener(_OnNextPressed);
        _menuButton.onClick.AddListener(() => SceneManager.LoadScene("LevelSelect"));
    }

    private void _OnNextPressed()
    {
        int next = GameManager.Instance.CurrentLevelId + 1;
        if (GameManager.Instance.LoadLevel(next))
            SceneManager.LoadScene("Gameplay");
        else
            SceneManager.LoadScene("LevelSelect");
    }
}
```

### Task 14: Verify Milestone 2

Test full game flow: TitleScreen → LevelSelect → Gameplay → WinScreen → next level or menu.
Document in `plans/2026-02-16-phase3-unity-blockshift/milestone2-completion.txt`

---

## Milestone 3: Polish + Assets

### Task 15: Localization

Unity uses a Localization package from the Package Manager:
1. Window → Package Manager → Unity Registry → Localization
2. Add: `com.unity.localization`
3. Create String Tables for EN/JA/KO
4. Use `LocalizedString` components on Text labels

Keys match Godot translations.csv:
- BUTTON_PLAY, LABEL_LEVEL, LABEL_MOVES, etc.

### Task 16: AdManager Stub

Create `Assets/Scripts/Core/AdManager.cs` matching Godot's stub behavior:
```csharp
using System.Collections;
using UnityEngine;

public class AdManager : MonoBehaviour
{
    public static AdManager Instance { get; private set; }

    public event System.Action OnAdCompleted;
    public event System.Action OnAdSkipped;

    private bool _isShowing;

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
        DontDestroyOnLoad(gameObject);
    }

    public void ShowInterstitial() => StartCoroutine(_ShowAdCoroutine());

    private IEnumerator _ShowAdCoroutine()
    {
        if (_isShowing) yield break;
        _isShowing = true;
        Debug.Log("AdManager: [STUB] Showing interstitial...");
        yield return new WaitForSeconds(2f);
        _isShowing = false;
        OnAdCompleted?.Invoke();
    }

    public bool IsAdAvailable() => true;
}
```

### Task 17: Accessibility

Unity accessibility via `AccessibilityNode` (Unity 2023+):
- Add accessibility names to all interactive elements
- Or use `gameObject.name` as fallback for VoiceOver

### Task 18: Verify Milestone 3

Document in `plans/2026-02-16-phase3-unity-blockshift/milestone3-completion.txt`

---

## Milestone 4: iOS Validation

### Task 19: Configure iOS Build Settings

In Unity Editor:
- File → Build Settings → iOS → Switch Platform
- Player Settings:
  - Bundle ID: com.apppractice.blockshift
  - Version: 0.1.0
  - Min iOS: 18.0

### Task 20: Export iOS Xcode Project

```bash
UNITY_PATH=$(ls -d /Applications/Unity/Hub/Editor/6000.0.*/Unity.app/Contents/MacOS/Unity | tail -1)
"$UNITY_PATH" \
    -projectPath "$(pwd)/unity-games/BlockShift" \
    -buildTarget iOS \
    -executeMethod BuildScript.BuildIOS \
    -quit
```

Create `Assets/Editor/BuildScript.cs` for CLI builds:
```csharp
using UnityEditor;
using UnityEditor.Build.Reporting;

public class BuildScript
{
    public static void BuildIOS()
    {
        var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
        {
            scenes = new[] { "Assets/Scenes/TitleScreen.unity",
                             "Assets/Scenes/LevelSelect.unity",
                             "Assets/Scenes/Gameplay.unity",
                             "Assets/Scenes/WinScreen.unity" },
            locationPathName = "build/BlockShift-iOS",
            target = BuildTarget.iOS,
            options = BuildOptions.Development
        });

        if (report.summary.result == BuildResult.Succeeded)
            UnityEngine.Debug.Log($"Build succeeded: {report.summary.totalSize} bytes");
        else
            UnityEngine.Debug.LogError($"Build failed");
    }
}
```

### Task 21: Build .app from Xcode Project

```bash
cd unity-games/BlockShift/build/BlockShift-iOS
xcodebuild \
    -workspace Unity-iPhone.xcworkspace \
    -scheme Unity-iPhone \
    -configuration Debug \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,id=FED880D0-7746-427C-9FF9-ABE4818E9FE5" \
    -derivedDataPath DerivedData \
    build

# .app path:
APP_PATH="DerivedData/Build/Products/Debug-iphonesimulator/BlockShift.app"
```

### Task 22: Install and Test on Device Matrix

Same UDIDs as Godot validation (in ios-validate.sh):
```bash
xcrun simctl install FED880D0-7746-427C-9FF9-ABE4818E9FE5 "$APP_PATH"
xcrun simctl launch FED880D0-7746-427C-9FF9-ABE4818E9FE5 com.apppractice.blockshift
xcrun simctl io FED880D0-7746-427C-9FF9-ABE4818E9FE5 screenshot TestArtifacts/screenshots/unity-iphone16.png
```

Repeat for: iPhone SE, iPhone 16 Pro Max, iPad Pro 13"

### Task 23: Performance Profiling

Use Unity Profiler (Window → Analysis → Profiler):
- Normal gameplay: target 60 FPS
- Stress test: create level_stress.json for Unity levels dir

### Task 24: Binary Size

```bash
du -sh unity-games/BlockShift/build/BlockShift-iOS/*.ipa
```

### Task 25: Fill Comparison Report (Unity Column)

Update `games-shared/comparison-report-template.md` with Unity data.

### Task 26: Update Feature Checklist (Unity Column)

Mark Unity items in `games-shared/feature-checklist.md`.

### Task 27: Verify Milestone 4

Document in `plans/2026-02-16-phase3-unity-blockshift/milestone4-completion.txt`

---

## Key Differences: Unity vs Godot

| Aspect | Godot | Unity |
|--------|-------|-------|
| Scene creation | Editor required | Editor required |
| Script language | GDScript | C# |
| Singletons | Autoload | DontDestroyOnLoad MonoBehaviour |
| Animations | Tween node | Coroutines or DOTween |
| Input | InputEvent classes | IPointerDownHandler, etc. |
| Localization | built-in CSV | com.unity.localization package |
| Audio | AudioStreamPlayer | AudioSource + AudioClip |
| JSON | JSON.parse_string() | JsonUtility.FromJson<T>() |
| iOS export | Needs templates (.tpz) | Needs Xcode, no extra templates |
| CLI export | godot --export-debug | Unity -executeMethod |

## C# Style Guide (per CLAUDE.md)

- PascalCase for classes, methods, properties
- camelCase for local variables and parameters
- Private fields: `_camelCase`
- Use `var` for obvious types
- Null-conditional operators: `?.`, `??`
- Pattern matching for type checks
