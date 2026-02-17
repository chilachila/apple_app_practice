using System.Collections;
using UnityEngine;
using UnityEngine.EventSystems;

/// <summary>
/// Handles touch and mouse input for block selection and swipe movement.
/// Implements Unity IPointer interfaces for UI interaction.
/// Note: Y-axis convention — Unity screen Y increases upward, but grid Y increases downward.
/// Swipe down (negative screen delta.y) maps to direction (0, 1).
/// </summary>
public class TouchInputHandler : MonoBehaviour,
    IPointerDownHandler, IDragHandler, IPointerUpHandler
{
    private GridManager _grid;
    private Vector2 _touchStart;
    private string _selectedBlockId;
    private bool _isTouching;
    private const float MinSwipeDistance = 30f;

    /// <summary>Fires when a valid swipe is detected on a block.</summary>
    public event System.Action<string, Vector2Int> OnSwipeDetected;

    public void Setup(GridManager grid) => _grid = grid;

    public void OnPointerDown(PointerEventData eventData)
    {
        if (GameManager.Instance?.State != GameManager.GameState.Playing) return;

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
