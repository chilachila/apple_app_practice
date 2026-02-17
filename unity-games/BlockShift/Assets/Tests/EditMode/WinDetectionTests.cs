using NUnit.Framework;
using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// Edit-mode tests for win detection logic (extracted from GameManager).
/// Tests pure logic without MonoBehaviour lifecycle.
/// </summary>
[TestFixture]
public class WinDetectionTests
{
    // ─── CheckWin helper (mirrors GameManager.CheckWin logic) ────────────────

    /// <summary>
    /// Win = every target cell is occupied by exactly one block.
    /// Block position keys are "blockId", target positions are int[2].
    /// </summary>
    private static bool CheckWin(
        List<TargetData> targets,
        Dictionary<string, Vector2Int> blockPositions)
    {
        if (targets == null || targets.Count == 0) return false;
        foreach (var target in targets)
        {
            var targetPos = new Vector2Int(target.position[0], target.position[1]);
            bool covered = false;
            foreach (var kv in blockPositions)
            {
                if (kv.Value == targetPos) { covered = true; break; }
            }
            if (!covered) return false;
        }
        return true;
    }

    // ─── Win cases ────────────────────────────────────────────────────────────

    [Test]
    public void CheckWin_AllTargetsCovered_ReturnsTrue()
    {
        var targets = new List<TargetData>
        {
            new TargetData { id = "t1", position = new int[] { 3, 4 } }
        };
        var positions = new Dictionary<string, Vector2Int>
        {
            { "b1", new Vector2Int(3, 4) }
        };

        Assert.IsTrue(CheckWin(targets, positions));
    }

    [Test]
    public void CheckWin_MultipleTargets_AllCovered_ReturnsTrue()
    {
        var targets = new List<TargetData>
        {
            new TargetData { id = "t1", position = new int[] { 0, 4 } },
            new TargetData { id = "t2", position = new int[] { 4, 4 } }
        };
        var positions = new Dictionary<string, Vector2Int>
        {
            { "b1", new Vector2Int(0, 4) },
            { "b2", new Vector2Int(4, 4) }
        };

        Assert.IsTrue(CheckWin(targets, positions));
    }

    // ─── Non-win cases ────────────────────────────────────────────────────────

    [Test]
    public void CheckWin_TargetNotCovered_ReturnsFalse()
    {
        var targets = new List<TargetData>
        {
            new TargetData { id = "t1", position = new int[] { 3, 4 } }
        };
        var positions = new Dictionary<string, Vector2Int>
        {
            { "b1", new Vector2Int(1, 1) }  // Wrong position
        };

        Assert.IsFalse(CheckWin(targets, positions));
    }

    [Test]
    public void CheckWin_OneOfTwoTargetsUncovered_ReturnsFalse()
    {
        var targets = new List<TargetData>
        {
            new TargetData { id = "t1", position = new int[] { 0, 4 } },
            new TargetData { id = "t2", position = new int[] { 4, 4 } }
        };
        var positions = new Dictionary<string, Vector2Int>
        {
            { "b1", new Vector2Int(0, 4) },
            { "b2", new Vector2Int(2, 2) }  // b2 not on t2
        };

        Assert.IsFalse(CheckWin(targets, positions));
    }

    [Test]
    public void CheckWin_EmptyTargets_ReturnsFalse()
    {
        var targets = new List<TargetData>();
        var positions = new Dictionary<string, Vector2Int>
        {
            { "b1", new Vector2Int(3, 4) }
        };

        Assert.IsFalse(CheckWin(targets, positions));
    }

    [Test]
    public void CheckWin_NoBlocks_ReturnsFalse()
    {
        var targets = new List<TargetData>
        {
            new TargetData { id = "t1", position = new int[] { 3, 4 } }
        };
        var positions = new Dictionary<string, Vector2Int>();

        Assert.IsFalse(CheckWin(targets, positions));
    }

    // ─── Edge cases ───────────────────────────────────────────────────────────

    [Test]
    public void CheckWin_SameBlockOnBothTargets_ReturnsFalse()
    {
        // Two targets, one block covering both only if they were same cell (impossible in practice)
        var targets = new List<TargetData>
        {
            new TargetData { id = "t1", position = new int[] { 0, 4 } },
            new TargetData { id = "t2", position = new int[] { 1, 4 } }
        };
        // Only 1 block, can only cover 1 target
        var positions = new Dictionary<string, Vector2Int>
        {
            { "b1", new Vector2Int(0, 4) }
        };

        Assert.IsFalse(CheckWin(targets, positions));
    }
}
