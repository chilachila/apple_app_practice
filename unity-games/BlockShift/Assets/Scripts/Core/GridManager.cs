using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

/// <summary>
/// Manages the puzzle grid: block placement, movement validation, and win detection.
/// Renders grid cells as UI Images. Blocks are child GameObjects with Block components.
/// </summary>
public class GridManager : MonoBehaviour
{
    /// <summary>Fires when all blocks reach their target positions.</summary>
    public event System.Action OnPuzzleSolved;

    private Dictionary<string, Block> _blocks = new();
    private string[,] _grid;  // [col, row] → block_id or null
    private Vector2Int _gridSize;
    private float _cellSize;
    private RectTransform _gridRect;

    public Dictionary<string, Block> Blocks => _blocks;

    /// <summary>Initializes grid from level data: draws background cells, creates blocks.</summary>
    public void Setup(LevelJson levelData)
    {
        _gridRect = GetComponent<RectTransform>();
        _gridSize = new Vector2Int(levelData.grid_size[0], levelData.grid_size[1]);
        _grid = new string[_gridSize.x, _gridSize.y];
        _CalculateCellSize();
        _DrawGrid(levelData);
        _CreateBlocks(levelData);
    }

    private void _CalculateCellSize()
    {
        var size = _gridRect.rect.size;
        float cellW = size.x / _gridSize.x;
        float cellH = size.y / _gridSize.y;
        _cellSize = Mathf.Min(cellW, cellH);
    }

    private void _DrawGrid(LevelJson levelData)
    {
        Color cellColor = new Color(0.21f, 0.23f, 0.28f);      // #353B48
        Color gridLineColor = new Color(0.39f, 0.43f, 0.45f);  // #636E72
        Color targetColor = new Color(1f, 1f, 1f, 0.5f);       // #FFFFFF80

        // Build target lookup
        var targetSet = new HashSet<Vector2Int>();
        foreach (var t in levelData.target)
            targetSet.Add(new Vector2Int(t.position[0], t.position[1]));

        for (int y = 0; y < _gridSize.y; y++)
        {
            for (int x = 0; x < _gridSize.x; x++)
            {
                var cellGO = new GameObject($"Cell_{x}_{y}");
                cellGO.transform.SetParent(transform, false);
                var image = cellGO.AddComponent<Image>();
                image.color = cellColor;
                var rt = cellGO.GetComponent<RectTransform>();
                rt.anchorMin = rt.anchorMax = new Vector2(0, 1);
                rt.pivot = new Vector2(0, 1);
                rt.anchoredPosition = new Vector2(x * _cellSize, -(y * _cellSize));
                rt.sizeDelta = new Vector2(_cellSize, _cellSize);

                // Highlight target cells
                if (targetSet.Contains(new Vector2Int(x, y)))
                {
                    var targetGO = new GameObject($"Target_{x}_{y}");
                    targetGO.transform.SetParent(cellGO.transform, false);
                    var tImage = targetGO.AddComponent<Image>();
                    tImage.color = targetColor;
                    var tRt = targetGO.GetComponent<RectTransform>();
                    tRt.anchorMin = Vector2.zero;
                    tRt.anchorMax = Vector2.one;
                    tRt.offsetMin = new Vector2(2, 2);
                    tRt.offsetMax = new Vector2(-2, -2);
                }
            }
        }
    }

    private void _CreateBlocks(LevelJson levelData)
    {
        foreach (var blockData in levelData.blocks)
        {
            var blockGO = new GameObject($"Block_{blockData.id}");
            blockGO.transform.SetParent(transform, false);

            var rt = blockGO.AddComponent<RectTransform>();
            rt.anchorMin = rt.anchorMax = new Vector2(0, 1);
            rt.pivot = new Vector2(0.5f, 0.5f);

            var block = blockGO.AddComponent<Block>();
            var pos = new Vector2Int(blockData.position[0], blockData.position[1]);
            block.Setup(blockData.id, blockData.color, pos, _cellSize);
            rt.anchoredPosition = Block.GridToAnchoredPos(pos, _cellSize);

            _blocks[blockData.id] = block;
            _grid[pos.x, pos.y] = blockData.id;
        }
    }

    /// <summary>Converts screen position to grid coordinates.</summary>
    public Vector2Int WorldToGrid(Vector2 screenPos)
    {
        RectTransformUtility.ScreenPointToLocalPointInRectangle(
            _gridRect, screenPos, null, out Vector2 localPos);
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
        pos.x >= 0 && pos.x < _gridSize.x &&
        pos.y >= 0 && pos.y < _gridSize.y;

    /// <summary>Attempts to move block in direction. Coroutine — yield to wait for animation.</summary>
    /// <returns>True if move was successful (block moved and animation complete).</returns>
    public IEnumerator TryMoveBlock(string blockId, Vector2Int direction)
    {
        if (!_blocks.TryGetValue(blockId, out Block block)) yield break;
        if (block.CurrentState != Block.State.Idle) yield break;

        var newPos = block.GridPos + direction;
        if (!IsValidCell(newPos) || _grid[newPos.x, newPos.y] != null)
        {
            AudioManager.Instance?.PlaySfx("block_invalid");
            yield break;
        }

        var oldPos = block.GridPos;
        _grid[oldPos.x, oldPos.y] = null;
        _grid[newPos.x, newPos.y] = blockId;
        block.SlideTo(newPos, _cellSize);

        GameManager.Instance.IncrementMoves();
        AudioManager.Instance?.PlaySfx("block_slide");

        // Wait for animation to complete
        bool done = false;
        System.Action onDone = () => done = true;
        block.OnSlideFinished += onDone;
        yield return new WaitUntil(() => done);
        block.OnSlideFinished -= onDone;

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
}
