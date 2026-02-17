using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// Singleton managing game state, level loading, move counting, and win detection.
/// Persists across scenes via DontDestroyOnLoad.
/// </summary>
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

    /// <summary>Loads a level by ID. Returns false if level file not found.</summary>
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
    public float GetTimeLimit() => CurrentLevel.time_limit_seconds;

    public void IncrementMoves()
    {
        MoveCount++;
        OnMoveMade?.Invoke(MoveCount);
    }

    /// <summary>Checks if all block positions match their targets.</summary>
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
        if (SaveManager.Instance != null)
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
