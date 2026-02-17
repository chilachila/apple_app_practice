using System;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

/// <summary>
/// CLI build script for Unity iOS export.
/// Usage: Unity -executeMethod BuildScript.BuildIOS -projectPath . -quit
/// </summary>
public static class BuildScript
{
    private static readonly string[] Scenes =
    {
        "Assets/Scenes/TitleScreen.unity",
        "Assets/Scenes/LevelSelect.unity",
        "Assets/Scenes/Gameplay.unity",
        "Assets/Scenes/WinScreen.unity",
    };

    public static void BuildIOS()
    {
        string outputPath = "build/BlockShift-iOS";

        var options = new BuildPlayerOptions
        {
            scenes = Scenes,
            locationPathName = outputPath,
            target = BuildTarget.iOS,
            options = BuildOptions.Development,
        };

        var report = BuildPipeline.BuildPlayer(options);
        var summary = report.summary;

        if (summary.result == BuildResult.Succeeded)
        {
            Debug.Log($"iOS build succeeded: {summary.totalSize} bytes → {outputPath}");
            Console.WriteLine($"BUILD_SUCCESS: {outputPath}");
        }
        else
        {
            Debug.LogError($"iOS build FAILED with {summary.totalErrors} errors");
            Console.Error.WriteLine("BUILD_FAILED");
            EditorApplication.Exit(1);
        }
    }
}
