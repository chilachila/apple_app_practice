using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using TMPro;

/// <summary>Win screen — shows completion stats and navigates to next level or level select.</summary>
public class WinScreenController : MonoBehaviour
{
    [SerializeField] private TextMeshProUGUI _levelLabel;
    [SerializeField] private TextMeshProUGUI _movesLabel;
    [SerializeField] private TextMeshProUGUI _parLabel;
    [SerializeField] private TextMeshProUGUI _timeLabel;
    [SerializeField] private Button _nextButton;
    [SerializeField] private Button _menuButton;

    private void Start()
    {
        if (GameManager.Instance == null)
        {
            Debug.LogError("WinScreenController: GameManager not found");
            SceneManager.LoadScene("TitleScreen");
            return;
        }

        var gm = GameManager.Instance;
        _levelLabel.text = $"Level {gm.CurrentLevelId} Complete!";
        _movesLabel.text = $"Moves: {gm.MoveCount}";
        _parLabel.text = $"Par: {gm.GetParMoves()}";
        _timeLabel.text = $"Time: {_FormatTime(gm.ElapsedTime)}";

        if (gm.MoveCount <= gm.GetParMoves())
            _movesLabel.text += " ⭐";

        _nextButton.onClick.AddListener(_OnNextPressed);
        _menuButton.onClick.AddListener(() =>
        {
            AudioManager.Instance?.PlaySfx("button_tap");
            SceneManager.LoadScene("LevelSelect");
        });
    }

    private void _OnNextPressed()
    {
        AudioManager.Instance?.PlaySfx("button_tap");
        int next = GameManager.Instance.CurrentLevelId + 1;
        if (GameManager.Instance.LoadLevel(next))
            SceneManager.LoadScene("Gameplay");
        else
            SceneManager.LoadScene("LevelSelect");
    }

    private static string _FormatTime(float seconds)
    {
        int mins = (int)seconds / 60;
        int secs = (int)seconds % 60;
        return $"{mins}:{secs:D2}";
    }
}
