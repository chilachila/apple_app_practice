using UnityEngine;

/// <summary>
/// Loads level JSON files from Resources/Levels/.
/// Level files must be named level_001.json, level_002.json, etc.
/// </summary>
public static class LevelLoader
{
    /// <summary>Loads a level by ID from Resources/Levels/level_NNN.json.</summary>
    /// <returns>Parsed LevelJson or null if not found / schema mismatch.</returns>
    public static LevelJson LoadLevel(int levelId)
    {
        string path = $"Levels/level_{levelId:D3}";
        TextAsset jsonAsset = Resources.Load<TextAsset>(path);
        if (jsonAsset == null)
        {
            Debug.LogError($"Level not found at Resources/{path}");
            return null;
        }

        LevelJson data = JsonUtility.FromJson<LevelJson>(jsonAsset.text);
        if (data == null)
        {
            Debug.LogError($"Failed to parse JSON for level {levelId}");
            return null;
        }

        if (data.schema_version != 1)
        {
            Debug.LogError($"Unknown schema_version {data.schema_version} in level {levelId}");
            return null;
        }

        return data;
    }
}
