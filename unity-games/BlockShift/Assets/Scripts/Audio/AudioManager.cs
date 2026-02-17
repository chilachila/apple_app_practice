using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// Singleton managing SFX playback. Uses Resources.Load from Resources/Audio/.
/// Settings persisted via PlayerPrefs ("audio_mute").
/// </summary>
public class AudioManager : MonoBehaviour
{
    public static AudioManager Instance { get; private set; }

    private Dictionary<string, AudioClip> _clips = new();
    private AudioSource _source;
    private bool _muted;

    private static readonly string[] SfxNames =
    {
        "block_slide", "block_invalid", "level_complete", "button_tap"
    };

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
        DontDestroyOnLoad(gameObject);

        _source = gameObject.AddComponent<AudioSource>();
        _LoadSettings();
        _LoadClips();
    }

    private void _LoadClips()
    {
        foreach (var name in SfxNames)
        {
            var clip = Resources.Load<AudioClip>($"Audio/{name}");
            if (clip != null)
                _clips[name] = clip;
            else
                Debug.LogWarning($"AudioManager: clip not found at Resources/Audio/{name}");
        }
    }

    private void _LoadSettings()
    {
        _muted = PlayerPrefs.GetInt("audio_mute", 0) == 1;
    }

    public void PlaySfx(string soundName)
    {
        if (_muted) return;
        if (_clips.TryGetValue(soundName, out AudioClip clip))
            _source.PlayOneShot(clip);
        else
            Debug.LogWarning($"AudioManager: sound '{soundName}' not loaded");
    }

    public void SetMute(bool muted)
    {
        _muted = muted;
        PlayerPrefs.SetInt("audio_mute", muted ? 1 : 0);
        PlayerPrefs.Save();
    }

    public bool IsMuted => _muted;
}
