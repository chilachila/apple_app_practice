using System.Collections;
using UnityEngine;
using UnityEngine.UI;

/// <summary>
/// Represents a single colored block on the puzzle grid.
/// Handles visual state, slide animation (coroutine), and highlight.
/// </summary>
public class Block : MonoBehaviour
{
    public enum State { Idle, Sliding }

    public string BlockId { get; private set; }
    public Vector2Int GridPos { get; private set; }
    public State CurrentState { get; private set; } = State.Idle;

    private Image _image;
    private Color _baseColor;
    private const float SlideTime = 0.2f;

    /// <summary>Fires when slide animation completes.</summary>
    public event System.Action OnSlideFinished;

    private void Awake()
    {
        _image = GetComponent<Image>();
        if (_image == null)
            _image = gameObject.AddComponent<Image>();
    }

    /// <summary>Initializes block with id, color, grid position, and cell size.</summary>
    public void Setup(string blockId, string colorHex, Vector2Int gridPos, float cellSize)
    {
        BlockId = blockId;
        GridPos = gridPos;

        if (ColorUtility.TryParseHtmlString(colorHex, out Color color))
            _baseColor = color;
        else
        {
            Debug.LogWarning($"Block {blockId}: invalid color '{colorHex}', using gray");
            _baseColor = Color.gray;
        }
        _image.color = _baseColor;

        var rt = GetComponent<RectTransform>();
        rt.sizeDelta = new Vector2(cellSize - 4, cellSize - 4);
    }

    /// <summary>Slides block to new grid position with cubic ease-out animation.</summary>
    public void SlideTo(Vector2Int newGridPos, float cellSize)
    {
        GridPos = newGridPos;
        CurrentState = State.Sliding;
        Vector2 targetPos = GridToAnchoredPos(newGridPos, cellSize);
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
            float t = Mathf.Clamp01(elapsed / SlideTime);
            // Cubic ease out: f(t) = 1 - (1-t)^3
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

    public static Vector2 GridToAnchoredPos(Vector2Int gridPos, float cellSize) =>
        new Vector2(gridPos.x * cellSize + cellSize / 2f,
                    -(gridPos.y * cellSize + cellSize / 2f));
}
