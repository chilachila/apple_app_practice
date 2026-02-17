using System.Collections;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using TMPro;

/// <summary>
/// Gameplay scene controller: initializes grid, connects HUD updates and pause menu.
/// Attach to a root GameObject in the Gameplay scene.
/// </summary>
public class GameplayController : MonoBehaviour
{
    [SerializeField] private GridManager _gridManager;
    [SerializeField] private TouchInputHandler _touchInput;
    [SerializeField] private TextMeshProUGUI _levelLabel;
    [SerializeField] private TextMeshProUGUI _moveLabel;
    [SerializeField] private TextMeshProUGUI _parLabel;
    [SerializeField] private TextMeshProUGUI _timerLabel;
    [SerializeField] private Button _pauseButton;
    [SerializeField] private GameObject _pauseMenu;
    [SerializeField] private Button _resumeButton;
    [SerializeField] private Button _restartButton;
    [SerializeField] private Button _quitButton;

    private float _timeLimit = -1f;

    private void Start()
    {
        if (GameManager.Instance == null || GameManager.Instance.CurrentLevel == null)
        {
            Debug.LogError("GameplayController: No level loaded");
            return;
        }

        _gridManager.Setup(GameManager.Instance.CurrentLevel);
        _touchInput.Setup(_gridManager);

        _gridManager.OnPuzzleSolved += _OnPuzzleSolved;
        _touchInput.OnSwipeDetected += _OnSwipe;
        GameManager.Instance.OnMoveMade += _OnMoveMade;

        _pauseButton.onClick.AddListener(_OnPause);
        _resumeButton.onClick.AddListener(_OnResume);
        _restartButton.onClick.AddListener(_OnRestart);
        _quitButton.onClick.AddListener(_OnQuit);

        _pauseMenu.SetActive(false);
        _SetupHud();
    }

    private void _SetupHud()
    {
        var gm = GameManager.Instance;
        _levelLabel.text = $"Level {gm.CurrentLevelId}";
        _moveLabel.text = "Moves: 0";
        _parLabel.text = $"Par: {gm.GetParMoves()}";
        _timeLimit = gm.GetTimeLimit();
        _timerLabel.gameObject.SetActive(_timeLimit > 0);
    }

    private void Update()
    {
        if (GameManager.Instance?.State != GameManager.GameState.Playing) return;
        if (_timeLimit > 0)
        {
            float remaining = _timeLimit - GameManager.Instance.ElapsedTime;
            _timerLabel.text = _FormatTime(Mathf.Max(remaining, 0));
            if (remaining <= 0)
                GameManager.Instance.SetState(GameManager.GameState.Paused);
        }
    }

    private void _OnMoveMade(int count) => _moveLabel.text = $"Moves: {count}";

    private void _OnSwipe(string blockId, Vector2Int direction)
    {
        StartCoroutine(_gridManager.TryMoveBlock(blockId, direction));
    }

    private void _OnPuzzleSolved()
    {
        AudioManager.Instance?.PlaySfx("level_complete");
        GameManager.Instance.CompleteLevel();
        StartCoroutine(_TransitionToWin());
    }

    private IEnumerator _TransitionToWin()
    {
        yield return new WaitForSeconds(1f);
        SceneManager.LoadScene("WinScreen");
    }

    private void _OnPause()
    {
        AudioManager.Instance?.PlaySfx("button_tap");
        GameManager.Instance.SetState(GameManager.GameState.Paused);
        Time.timeScale = 0f;
        _pauseMenu.SetActive(true);
    }

    private void _OnResume()
    {
        AudioManager.Instance?.PlaySfx("button_tap");
        _pauseMenu.SetActive(false);
        Time.timeScale = 1f;
        GameManager.Instance.SetState(GameManager.GameState.Playing);
    }

    private void _OnRestart()
    {
        AudioManager.Instance?.PlaySfx("button_tap");
        Time.timeScale = 1f;
        GameManager.Instance.LoadLevel(GameManager.Instance.CurrentLevelId);
        SceneManager.LoadScene("Gameplay");
    }

    private void _OnQuit()
    {
        AudioManager.Instance?.PlaySfx("button_tap");
        Time.timeScale = 1f;
        SceneManager.LoadScene("LevelSelect");
    }

    private static string _FormatTime(float seconds)
    {
        int mins = (int)seconds / 60;
        int secs = (int)seconds % 60;
        return $"{mins}:{secs:D2}";
    }
}
