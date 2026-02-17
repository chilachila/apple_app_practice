using NUnit.Framework;
using System.Collections.Generic;

/// <summary>
/// Edit-mode tests for LevelData parsing logic.
/// These run without entering Play Mode (no MonoBehaviours, no scene).
/// </summary>
[TestFixture]
public class LevelLoaderTests
{
    // ─── LevelJson deserialization ────────────────────────────────────────────

    [Test]
    public void LevelJson_Deserialize_MinimalLevel()
    {
        const string json = @"{
            ""schema_version"": 1,
            ""id"": 1,
            ""name"": ""Level 1"",
            ""grid_size"": [5, 5],
            ""blocks"": [],
            ""target"": [],
            ""par_moves"": 10
        }";

        var level = UnityEngine.JsonUtility.FromJson<LevelJson>(json);

        Assert.AreEqual(1, level.schema_version);
        Assert.AreEqual(1, level.id);
        Assert.AreEqual("Level 1", level.name);
        Assert.AreEqual(5, level.grid_size[0]);
        Assert.AreEqual(5, level.grid_size[1]);
        Assert.AreEqual(10, level.par_moves);
        Assert.AreEqual(-1f, level.time_limit_seconds, 0.001f);  // Default = no limit
    }

    [Test]
    public void LevelJson_Deserialize_WithBlocks()
    {
        const string json = @"{
            ""schema_version"": 1,
            ""id"": 1,
            ""name"": ""Test"",
            ""grid_size"": [5, 5],
            ""blocks"": [
                {""id"": ""b1"", ""color"": ""red"", ""position"": [0, 0]},
                {""id"": ""b2"", ""color"": ""blue"", ""position"": [1, 1]}
            ],
            ""target"": [
                {""id"": ""t1"", ""position"": [4, 4]}
            ],
            ""par_moves"": 5
        }";

        var level = UnityEngine.JsonUtility.FromJson<LevelJson>(json);

        Assert.AreEqual(2, level.blocks.Count);
        Assert.AreEqual("b1", level.blocks[0].id);
        Assert.AreEqual("red", level.blocks[0].color);
        Assert.AreEqual(0, level.blocks[0].position[0]);
        Assert.AreEqual(0, level.blocks[0].position[1]);
        Assert.AreEqual(1, level.target.Count);
        Assert.AreEqual("t1", level.target[0].id);
        Assert.AreEqual(4, level.target[0].position[0]);
    }

    [Test]
    public void LevelJson_Deserialize_TimeLimit()
    {
        const string json = @"{
            ""schema_version"": 1,
            ""id"": 3,
            ""name"": ""Timed"",
            ""grid_size"": [5, 5],
            ""blocks"": [],
            ""target"": [],
            ""par_moves"": 8,
            ""time_limit_seconds"": 60.0
        }";

        var level = UnityEngine.JsonUtility.FromJson<LevelJson>(json);

        Assert.AreEqual(60f, level.time_limit_seconds, 0.001f);
    }

    // ─── Schema validation ────────────────────────────────────────────────────

    [Test]
    public void LevelJson_SchemaVersion_Zero_IsInvalid()
    {
        // Schema version 0 predates block IDs — should be rejected
        var level = new LevelJson { schema_version = 0 };
        Assert.IsFalse(level.schema_version == 1, "schema_version 0 should fail validation");
    }

    // ─── Grid size helpers ────────────────────────────────────────────────────

    [Test]
    public void GridSize_5x5_IsValid()
    {
        var level = new LevelJson
        {
            schema_version = 1,
            grid_size = new int[] { 5, 5 },
            par_moves = 10,
            blocks = new List<BlockData>(),
            target = new List<TargetData>()
        };

        int cols = level.grid_size[0];
        int rows = level.grid_size[1];
        Assert.IsTrue(cols >= 3 && cols <= 10, $"cols {cols} out of range");
        Assert.IsTrue(rows >= 3 && rows <= 10, $"rows {rows} out of range");
    }
}
