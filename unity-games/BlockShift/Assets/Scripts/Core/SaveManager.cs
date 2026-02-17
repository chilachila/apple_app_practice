using UnityEngine;

/// <summary>
/// Singleton managing level completion state via PlayerPrefs.
/// Keys: level_{id}_completed (int 0/1), level_{id}_best_moves (int).
/// </summary>
public class SaveManager : MonoBehaviour
{
    public static SaveManager Instance { get; private set; }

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

    /// <summary>Saves level completion and tracks best move count.</summary>
    /// <param name="levelId">Level ID (>= 1)</param>
    /// <param name="moves">Move count (> 0)</param>
    public void SaveLevelResult(int levelId, int moves)
    {
        if (levelId < 1)
        {
            Debug.LogError($"Invalid levelId: {levelId}");
            return;
        }
        if (moves <= 0)
        {
            Debug.LogError($"Invalid moves: {moves}");
            return;
        }

        PlayerPrefs.SetInt($"level_{levelId}_completed", 1);

        string bestKey = $"level_{levelId}_best_moves";
        int current = PlayerPrefs.GetInt(bestKey, int.MaxValue);
        if (moves < current)
            PlayerPrefs.SetInt(bestKey, moves);

        PlayerPrefs.Save();
    }

    public bool IsLevelCompleted(int levelId) =>
        PlayerPrefs.GetInt($"level_{levelId}_completed", 0) == 1;

    /// <returns>Best move count or -1 if level not completed.</returns>
    public int GetBestMoves(int levelId) =>
        IsLevelCompleted(levelId)
            ? PlayerPrefs.GetInt($"level_{levelId}_best_moves", -1)
            : -1;
}
