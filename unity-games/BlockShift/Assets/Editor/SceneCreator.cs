using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.UI;
using TMPro;

/// <summary>
/// Automates creation of all 4 BlockShift scenes.
/// Run once after opening project: Tools → BlockShift → Create All Scenes
/// Or headless: Unity -batchmode -executeMethod SceneCreator.CreateAllScenes -quit
/// </summary>
public static class SceneCreator
{
    private const string ScenesPath = "Assets/Scenes";

    [MenuItem("Tools/BlockShift/Create All Scenes")]
    public static void CreateAllScenes()
    {
        AssetDatabase.StartAssetEditing();
        try
        {
            CreateTitleScreen();
            CreateLevelSelect();
            CreateGameplay();
            CreateWinScreen();
            SetupBuildSettings();
        }
        finally
        {
            AssetDatabase.StopAssetEditing();
            AssetDatabase.Refresh();
        }
        Debug.Log("BlockShift: All 4 scenes created successfully.");
    }

    // ─── TitleScreen ────────────────────────────────────────────────────────

    private static void CreateTitleScreen()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);

        // Canvas
        var canvas = _MakeCanvas("Canvas");
        canvas.GetComponent<Canvas>().sortingOrder = 0;

        // Background
        var bg = _MakePanel(canvas, "Background", new Color(0.1f, 0.1f, 0.2f));
        _StretchFill(bg.GetComponent<RectTransform>());

        // Title label
        var title = _MakeTMP(canvas, "TitleLabel", "BLOCK SHIFT", 72, FontStyles.Bold);
        var tr = title.GetComponent<RectTransform>();
        tr.anchorMin = new Vector2(0.1f, 0.6f);
        tr.anchorMax = new Vector2(0.9f, 0.85f);
        tr.offsetMin = tr.offsetMax = Vector2.zero;

        // Play button
        var playBtn = _MakeButton(canvas, "PlayButton", "PLAY", new Color(0.2f, 0.7f, 0.3f));
        var pbTr = playBtn.GetComponent<RectTransform>();
        pbTr.anchorMin = new Vector2(0.25f, 0.35f);
        pbTr.anchorMax = new Vector2(0.75f, 0.50f);
        pbTr.offsetMin = pbTr.offsetMax = Vector2.zero;

        // Version label
        var ver = _MakeTMP(canvas, "VersionLabel", "v1.0", 18, FontStyles.Normal);
        var vtr = ver.GetComponent<RectTransform>();
        vtr.anchorMin = new Vector2(0f, 0f);
        vtr.anchorMax = new Vector2(1f, 0.1f);
        vtr.offsetMin = vtr.offsetMax = Vector2.zero;

        // Controller
        var ctrlGo = new GameObject("TitleScreenController");
        var ctrl = ctrlGo.AddComponent<TitleScreenController>();

        // Wire via SerializedObject so Inspector references are saved
        var so = new SerializedObject(ctrl);
        so.FindProperty("_playButton").objectReferenceValue = playBtn.GetComponent<Button>();
        so.FindProperty("_versionLabel").objectReferenceValue = ver.GetComponent<TextMeshProUGUI>();
        so.ApplyModifiedProperties();

        _SaveScene(scene, "TitleScreen");
    }

    // ─── LevelSelect ────────────────────────────────────────────────────────

    private static void CreateLevelSelect()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);

        var canvas = _MakeCanvas("Canvas");

        var bg = _MakePanel(canvas, "Background", new Color(0.12f, 0.12f, 0.22f));
        _StretchFill(bg.GetComponent<RectTransform>());

        var header = _MakeTMP(canvas, "HeaderLabel", "SELECT LEVEL", 48, FontStyles.Bold);
        var htr = header.GetComponent<RectTransform>();
        htr.anchorMin = new Vector2(0.05f, 0.80f);
        htr.anchorMax = new Vector2(0.95f, 0.95f);
        htr.offsetMin = htr.offsetMax = Vector2.zero;

        // Scroll container for level buttons
        var container = new GameObject("LevelButtonContainer");
        container.transform.SetParent(canvas.transform, false);
        var ctr = container.AddComponent<RectTransform>();
        ctr.anchorMin = new Vector2(0.05f, 0.25f);
        ctr.anchorMax = new Vector2(0.95f, 0.78f);
        ctr.offsetMin = ctr.offsetMax = Vector2.zero;
        var vlg = container.AddComponent<VerticalLayoutGroup>();
        vlg.spacing = 20;
        vlg.childControlHeight = true;
        vlg.childControlWidth = true;

        // Level button prefab (a single Button for instantiation reference)
        var lvlBtnPrefab = _MakeButton(canvas, "LevelButtonPrefab", "Level X", new Color(0.2f, 0.4f, 0.8f));
        lvlBtnPrefab.SetActive(false);  // Hidden — only used as prefab reference

        var backBtn = _MakeButton(canvas, "BackButton", "← BACK", new Color(0.4f, 0.4f, 0.4f));
        var bbTr = backBtn.GetComponent<RectTransform>();
        bbTr.anchorMin = new Vector2(0.1f, 0.05f);
        bbTr.anchorMax = new Vector2(0.5f, 0.18f);
        bbTr.offsetMin = bbTr.offsetMax = Vector2.zero;

        var ctrlGo = new GameObject("LevelSelectController");
        var ctrl = ctrlGo.AddComponent<LevelSelectController>();
        var so = new SerializedObject(ctrl);
        so.FindProperty("_buttonContainer").objectReferenceValue = container.GetComponent<Transform>();
        so.FindProperty("_levelButtonPrefab").objectReferenceValue = lvlBtnPrefab.GetComponent<Button>();
        so.FindProperty("_backButton").objectReferenceValue = backBtn.GetComponent<Button>();
        so.ApplyModifiedProperties();

        _SaveScene(scene, "LevelSelect");
    }

    // ─── Gameplay ────────────────────────────────────────────────────────────

    private static void CreateGameplay()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);

        var canvas = _MakeCanvas("Canvas");
        canvas.GetComponent<CanvasScaler>().referenceResolution = new Vector2(390, 844);

        var bg = _MakePanel(canvas, "Background", new Color(0.08f, 0.08f, 0.15f));
        _StretchFill(bg.GetComponent<RectTransform>());

        // HUD bar
        var hud = new GameObject("HUD");
        hud.transform.SetParent(canvas.transform, false);
        var hudTr = hud.AddComponent<RectTransform>();
        hudTr.anchorMin = new Vector2(0f, 0.88f);
        hudTr.anchorMax = new Vector2(1f, 1f);
        hudTr.offsetMin = hudTr.offsetMax = Vector2.zero;
        hud.AddComponent<HorizontalLayoutGroup>().childAlignment = TextAnchor.MiddleCenter;

        var levelLbl = _MakeTMP(hud, "LevelLabel", "Level 1", 28, FontStyles.Bold);
        var moveLbl = _MakeTMP(hud, "MoveLabel", "Moves: 0", 24, FontStyles.Normal);
        var parLbl = _MakeTMP(hud, "ParLabel", "Par: 10", 24, FontStyles.Normal);
        var timeLbl = _MakeTMP(hud, "TimeLabel", "0:00", 24, FontStyles.Normal);

        // Grid area
        var gridArea = new GameObject("GridArea");
        gridArea.transform.SetParent(canvas.transform, false);
        var gaTr = gridArea.AddComponent<RectTransform>();
        gaTr.anchorMin = new Vector2(0.05f, 0.20f);
        gaTr.anchorMax = new Vector2(0.95f, 0.87f);
        gaTr.offsetMin = gaTr.offsetMax = Vector2.zero;

        // Pause button
        var pauseBtn = _MakeButton(canvas, "PauseButton", "II", new Color(0.5f, 0.5f, 0.5f));
        var pbTr = pauseBtn.GetComponent<RectTransform>();
        pbTr.anchorMin = new Vector2(0.85f, 0.91f);
        pbTr.anchorMax = new Vector2(0.98f, 0.99f);
        pbTr.offsetMin = pbTr.offsetMax = Vector2.zero;

        // Pause menu (initially hidden)
        var pauseMenu = _MakePanel(canvas, "PauseMenu", new Color(0, 0, 0, 0.85f));
        _StretchFill(pauseMenu.GetComponent<RectTransform>());
        pauseMenu.SetActive(false);

        var resumeBtn = _MakeButton(pauseMenu, "ResumeButton", "RESUME", new Color(0.2f, 0.7f, 0.3f));
        _CenterButton(resumeBtn, 0.3f, 0.5f, 0.7f, 0.6f);

        var restartBtn = _MakeButton(pauseMenu, "RestartButton", "RESTART", new Color(0.8f, 0.5f, 0.2f));
        _CenterButton(restartBtn, 0.3f, 0.35f, 0.7f, 0.45f);

        var menuBtn = _MakeButton(pauseMenu, "MenuButton", "LEVEL SELECT", new Color(0.5f, 0.5f, 0.5f));
        _CenterButton(menuBtn, 0.3f, 0.20f, 0.7f, 0.30f);

        // GridManager
        var gridManagerGo = new GameObject("GridManager");
        var gridMgr = gridManagerGo.AddComponent<GridManager>();

        // TouchInputHandler (on GridArea)
        var touchHandler = gridArea.AddComponent<TouchInputHandler>();

        // GameplayController
        var ctrlGo = new GameObject("GameplayController");
        var ctrl = ctrlGo.AddComponent<GameplayController>();
        var so = new SerializedObject(ctrl);
        so.FindProperty("_gridManager").objectReferenceValue = gridMgr;
        so.FindProperty("_touchInput").objectReferenceValue = touchHandler;
        so.FindProperty("_levelLabel").objectReferenceValue = levelLbl.GetComponent<TextMeshProUGUI>();
        so.FindProperty("_moveLabel").objectReferenceValue = moveLbl.GetComponent<TextMeshProUGUI>();
        so.FindProperty("_parLabel").objectReferenceValue = parLbl.GetComponent<TextMeshProUGUI>();
        so.FindProperty("_timeLabel").objectReferenceValue = timeLbl.GetComponent<TextMeshProUGUI>();
        so.FindProperty("_pauseButton").objectReferenceValue = pauseBtn.GetComponent<Button>();
        so.FindProperty("_pauseMenu").objectReferenceValue = pauseMenu;
        so.FindProperty("_resumeButton").objectReferenceValue = resumeBtn.GetComponent<Button>();
        so.FindProperty("_restartButton").objectReferenceValue = restartBtn.GetComponent<Button>();
        so.FindProperty("_menuButton").objectReferenceValue = menuBtn.GetComponent<Button>();
        so.ApplyModifiedProperties();

        _SaveScene(scene, "Gameplay");
    }

    // ─── WinScreen ───────────────────────────────────────────────────────────

    private static void CreateWinScreen()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);

        var canvas = _MakeCanvas("Canvas");

        var bg = _MakePanel(canvas, "Background", new Color(0.05f, 0.2f, 0.1f));
        _StretchFill(bg.GetComponent<RectTransform>());

        var levelLbl = _MakeTMP(canvas, "LevelLabel", "Level 1 Complete!", 54, FontStyles.Bold);
        _AnchorLabel(levelLbl, 0.05f, 0.70f, 0.95f, 0.88f);

        var movesLbl = _MakeTMP(canvas, "MovesLabel", "Moves: 0", 36, FontStyles.Normal);
        _AnchorLabel(movesLbl, 0.1f, 0.55f, 0.9f, 0.68f);

        var parLbl = _MakeTMP(canvas, "ParLabel", "Par: 10", 30, FontStyles.Normal);
        _AnchorLabel(parLbl, 0.1f, 0.44f, 0.9f, 0.54f);

        var timeLbl = _MakeTMP(canvas, "TimeLabel", "Time: 0:00", 30, FontStyles.Normal);
        _AnchorLabel(timeLbl, 0.1f, 0.33f, 0.9f, 0.43f);

        var nextBtn = _MakeButton(canvas, "NextButton", "NEXT LEVEL →", new Color(0.2f, 0.7f, 0.3f));
        var ntr = nextBtn.GetComponent<RectTransform>();
        ntr.anchorMin = new Vector2(0.15f, 0.15f);
        ntr.anchorMax = new Vector2(0.85f, 0.28f);
        ntr.offsetMin = ntr.offsetMax = Vector2.zero;

        var menuBtn = _MakeButton(canvas, "MenuButton", "LEVEL SELECT", new Color(0.5f, 0.5f, 0.5f));
        var mtr = menuBtn.GetComponent<RectTransform>();
        mtr.anchorMin = new Vector2(0.25f, 0.05f);
        mtr.anchorMax = new Vector2(0.75f, 0.14f);
        mtr.offsetMin = mtr.offsetMax = Vector2.zero;

        var ctrlGo = new GameObject("WinScreenController");
        var ctrl = ctrlGo.AddComponent<WinScreenController>();
        var so = new SerializedObject(ctrl);
        so.FindProperty("_levelLabel").objectReferenceValue = levelLbl.GetComponent<TextMeshProUGUI>();
        so.FindProperty("_movesLabel").objectReferenceValue = movesLbl.GetComponent<TextMeshProUGUI>();
        so.FindProperty("_parLabel").objectReferenceValue = parLbl.GetComponent<TextMeshProUGUI>();
        so.FindProperty("_timeLabel").objectReferenceValue = timeLbl.GetComponent<TextMeshProUGUI>();
        so.FindProperty("_nextButton").objectReferenceValue = nextBtn.GetComponent<Button>();
        so.FindProperty("_menuButton").objectReferenceValue = menuBtn.GetComponent<Button>();
        so.ApplyModifiedProperties();

        _SaveScene(scene, "WinScreen");
    }

    // ─── Build Settings ──────────────────────────────────────────────────────

    private static void SetupBuildSettings()
    {
        var scenes = new EditorBuildSettingsScene[]
        {
            new EditorBuildSettingsScene(ScenesPath + "/TitleScreen.unity", true),
            new EditorBuildSettingsScene(ScenesPath + "/LevelSelect.unity", true),
            new EditorBuildSettingsScene(ScenesPath + "/Gameplay.unity", true),
            new EditorBuildSettingsScene(ScenesPath + "/WinScreen.unity", true),
        };
        EditorBuildSettings.scenes = scenes;
        Debug.Log("BlockShift: Build settings configured with 4 scenes.");
    }

    // ─── Helpers ─────────────────────────────────────────────────────────────

    private static GameObject _MakeCanvas(string name)
    {
        var go = new GameObject(name);
        var canvas = go.AddComponent<Canvas>();
        canvas.renderMode = RenderMode.ScreenSpaceOverlay;

        var scaler = go.AddComponent<CanvasScaler>();
        scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
        scaler.referenceResolution = new Vector2(390, 844);
        scaler.screenMatchMode = CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;
        scaler.matchWidthOrHeight = 0.5f;

        go.AddComponent<GraphicRaycaster>();
        return go;
    }

    private static GameObject _MakePanel(GameObject parent, string name, Color color)
    {
        var go = new GameObject(name);
        go.transform.SetParent(parent.transform, false);
        var img = go.AddComponent<Image>();
        img.color = color;
        go.AddComponent<RectTransform>();
        return go;
    }

    private static GameObject _MakeButton(GameObject parent, string name, string text, Color bgColor)
    {
        var go = new GameObject(name);
        go.transform.SetParent(parent.transform, false);
        var img = go.AddComponent<Image>();
        img.color = bgColor;
        var btn = go.AddComponent<Button>();
        btn.targetGraphic = img;

        var lblGo = new GameObject("Label");
        lblGo.transform.SetParent(go.transform, false);
        var tmp = lblGo.AddComponent<TextMeshProUGUI>();
        tmp.text = text;
        tmp.fontSize = 28;
        tmp.alignment = TextAlignmentOptions.Center;
        tmp.color = Color.white;
        var ltr = lblGo.GetComponent<RectTransform>();
        ltr.anchorMin = Vector2.zero;
        ltr.anchorMax = Vector2.one;
        ltr.offsetMin = ltr.offsetMax = Vector2.zero;

        go.AddComponent<RectTransform>();
        return go;
    }

    private static GameObject _MakeTMP(GameObject parent, string name, string text, float size, FontStyles style)
    {
        var go = new GameObject(name);
        go.transform.SetParent(parent.transform, false);
        var tmp = go.AddComponent<TextMeshProUGUI>();
        tmp.text = text;
        tmp.fontSize = size;
        tmp.fontStyle = style;
        tmp.alignment = TextAlignmentOptions.Center;
        tmp.color = Color.white;
        go.AddComponent<RectTransform>();
        return go;
    }

    private static void _StretchFill(RectTransform tr)
    {
        tr.anchorMin = Vector2.zero;
        tr.anchorMax = Vector2.one;
        tr.offsetMin = tr.offsetMax = Vector2.zero;
    }

    private static void _AnchorLabel(GameObject go, float xMin, float yMin, float xMax, float yMax)
    {
        var tr = go.GetComponent<RectTransform>();
        tr.anchorMin = new Vector2(xMin, yMin);
        tr.anchorMax = new Vector2(xMax, yMax);
        tr.offsetMin = tr.offsetMax = Vector2.zero;
    }

    private static void _CenterButton(GameObject btn, float xMin, float yMin, float xMax, float yMax)
    {
        var tr = btn.GetComponent<RectTransform>();
        tr.anchorMin = new Vector2(xMin, yMin);
        tr.anchorMax = new Vector2(xMax, yMax);
        tr.offsetMin = tr.offsetMax = Vector2.zero;
    }

    private static void _SaveScene(UnityEngine.SceneManagement.Scene scene, string sceneName)
    {
        var path = $"{ScenesPath}/{sceneName}.unity";
        EditorSceneManager.SaveScene(scene, path);
        Debug.Log($"BlockShift: Saved scene → {path}");
    }
}
