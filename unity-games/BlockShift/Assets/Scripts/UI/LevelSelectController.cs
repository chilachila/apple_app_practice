using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using TMPro;

/// <summary>Level select screen — shows 3 level buttons with completion status.</summary>
public class LevelSelectController : MonoBehaviour
{
    [SerializeField] private Transform _buttonContainer;
    [SerializeField] private Button _levelButtonPrefab;
    [SerializeField] private Button _backButton;

    private const int TotalLevels = 3;

    private void Start()
    {
        _backButton.onClick.AddListener(() =>
        {
            AudioManager.Instance?.PlaySfx("button_tap");
            SceneManager.LoadScene("TitleScreen");
        });
        _PopulateLevels();
    }

    private void _PopulateLevels()
    {
        for (int i = 1; i <= TotalLevels; i++)
        {
            int levelId = i;  // Capture for lambda
            var btn = Instantiate(_levelButtonPrefab, _buttonContainer);
            var label = btn.GetComponentInChildren<TextMeshProUGUI>();

            label.text = $"Level {levelId}";
            if (SaveManager.Instance != null && SaveManager.Instance.IsLevelCompleted(levelId))
            {
                int best = SaveManager.Instance.GetBestMoves(levelId);
                label.text += $"\n✓ Best: {best}";
            }

            // Accessibility name
            btn.GetComponent<UnityEngine.UI.Button>().name = $"LevelButton_{levelId}";

            btn.onClick.AddListener(() =>
            {
                AudioManager.Instance?.PlaySfx("button_tap");
                if (GameManager.Instance != null && GameManager.Instance.LoadLevel(levelId))
                    SceneManager.LoadScene("Gameplay");
                else
                    Debug.LogError($"Failed to load level {levelId}");
            });
        }
    }
}
