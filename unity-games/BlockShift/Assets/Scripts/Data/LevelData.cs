using System.Collections.Generic;
using UnityEngine;

/// <summary>Represents a block's initial placement in the level JSON.</summary>
[System.Serializable]
public class BlockData
{
    public string id;
    public string color;
    public int[] position;  // [col, row]
}

/// <summary>Represents a block's target position for win detection.</summary>
[System.Serializable]
public class TargetData
{
    public string id;
    public int[] position;  // [col, row]
}

/// <summary>Root level JSON structure matching games-shared/levels/*.json format.</summary>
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
    // Note: time_limit_seconds is nullable in JSON — use -1 sentinel
    public float time_limit_seconds = -1f;
}
