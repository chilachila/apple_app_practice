using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

/// <summary>Title screen — shows app name and routes to LevelSelect on Play.</summary>
public class TitleScreenController : MonoBehaviour
{
    [SerializeField] private Button _playButton;

    private void Start()
    {
        _playButton.onClick.AddListener(_OnPlayPressed);

        // Initialize persistent singletons in TitleScreen
        // (ensures GameManager, AudioManager, SaveManager are alive before gameplay)
        if (GameManager.Instance == null)
        {
            var gm = new GameObject("GameManager");
            gm.AddComponent<GameManager>();
        }
        if (AudioManager.Instance == null)
        {
            var am = new GameObject("AudioManager");
            am.AddComponent<AudioManager>();
        }
        if (SaveManager.Instance == null)
        {
            var sm = new GameObject("SaveManager");
            sm.AddComponent<SaveManager>();
        }
        if (AdManager.Instance == null)
        {
            var ad = new GameObject("AdManager");
            ad.AddComponent<AdManager>();
        }
    }

    private void _OnPlayPressed()
    {
        AudioManager.Instance?.PlaySfx("button_tap");
        SceneManager.LoadScene("LevelSelect");
    }
}
