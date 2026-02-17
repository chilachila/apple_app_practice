using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// Lightweight localization manager — same translation keys as Godot implementation.
/// Supports EN (default), JA, KO. Persists language selection via PlayerPrefs.
/// For Phase 3 comparison: mirrors GDScript tr() calls in a Unity-idiomatic way.
/// </summary>
public class LocalizationManager : MonoBehaviour
{
    public static LocalizationManager Instance { get; private set; }

    public string CurrentLanguage { get; private set; } = "en";

    private static readonly Dictionary<string, Dictionary<string, string>> _translations =
        new Dictionary<string, Dictionary<string, string>>
        {
            {
                "en", new Dictionary<string, string>
                {
                    { "BUTTON_PLAY",         "Play" },
                    { "BUTTON_BACK",         "← Back" },
                    { "BUTTON_RESUME",       "Resume" },
                    { "BUTTON_RESTART",      "Restart" },
                    { "BUTTON_NEXT_LEVEL",   "Next Level →" },
                    { "BUTTON_LEVEL_SELECT", "Level Select" },
                    { "LABEL_LEVEL",         "Level {0}" },
                    { "LABEL_MOVES",         "Moves: {0}" },
                    { "LABEL_PAR",           "Par: {0}" },
                    { "LABEL_TIME",          "Time: {0}" },
                    { "LABEL_BEST",          "Best: {0}" },
                    { "LABEL_LEVEL_COMPLETE","Complete!" },
                    { "LABEL_UNDER_PAR",     "★" },
                }
            },
            {
                "ja", new Dictionary<string, string>
                {
                    { "BUTTON_PLAY",         "プレイ" },
                    { "BUTTON_BACK",         "← 戻る" },
                    { "BUTTON_RESUME",       "再開" },
                    { "BUTTON_RESTART",      "やり直す" },
                    { "BUTTON_NEXT_LEVEL",   "次のレベル →" },
                    { "BUTTON_LEVEL_SELECT", "レベル選択" },
                    { "LABEL_LEVEL",         "レベル {0}" },
                    { "LABEL_MOVES",         "手数: {0}" },
                    { "LABEL_PAR",           "パー: {0}" },
                    { "LABEL_TIME",          "時間: {0}" },
                    { "LABEL_BEST",          "最良: {0}" },
                    { "LABEL_LEVEL_COMPLETE","クリア！" },
                    { "LABEL_UNDER_PAR",     "★" },
                }
            },
            {
                "ko", new Dictionary<string, string>
                {
                    { "BUTTON_PLAY",         "플레이" },
                    { "BUTTON_BACK",         "← 뒤로" },
                    { "BUTTON_RESUME",       "계속하기" },
                    { "BUTTON_RESTART",      "다시 시작" },
                    { "BUTTON_NEXT_LEVEL",   "다음 레벨 →" },
                    { "BUTTON_LEVEL_SELECT", "레벨 선택" },
                    { "LABEL_LEVEL",         "레벨 {0}" },
                    { "LABEL_MOVES",         "이동: {0}" },
                    { "LABEL_PAR",           "파: {0}" },
                    { "LABEL_TIME",          "시간: {0}" },
                    { "LABEL_BEST",          "최고: {0}" },
                    { "LABEL_LEVEL_COMPLETE","완료!" },
                    { "LABEL_UNDER_PAR",     "★" },
                }
            },
        };

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
        DontDestroyOnLoad(gameObject);
        CurrentLanguage = PlayerPrefs.GetString("language", _DetectSystemLanguage());
    }

    /// <summary>Translate a key. Supports {0} format placeholder (like string.Format).</summary>
    public string Tr(string key, object arg0 = null)
    {
        if (_translations.TryGetValue(CurrentLanguage, out var table) &&
            table.TryGetValue(key, out var value))
        {
            return arg0 != null ? string.Format(value, arg0) : value;
        }
        // Fallback to EN
        if (_translations["en"].TryGetValue(key, out var enValue))
        {
            return arg0 != null ? string.Format(enValue, arg0) : enValue;
        }
        return key;  // Return key if missing (visible in testing)
    }

    public void SetLanguage(string langCode)
    {
        if (_translations.ContainsKey(langCode))
        {
            CurrentLanguage = langCode;
            PlayerPrefs.SetString("language", langCode);
            PlayerPrefs.Save();
        }
    }

    private static string _DetectSystemLanguage()
    {
        return Application.systemLanguage switch
        {
            SystemLanguage.Japanese => "ja",
            SystemLanguage.Korean   => "ko",
            _                       => "en",
        };
    }
}
