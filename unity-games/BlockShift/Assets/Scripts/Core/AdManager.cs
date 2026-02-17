using System.Collections;
using UnityEngine;

/// <summary>
/// Ad manager stub simulating ad behavior without a real SDK.
/// Use real AdMob/Meta SDK in production by replacing the coroutine logic.
/// </summary>
public class AdManager : MonoBehaviour
{
    public static AdManager Instance { get; private set; }

    public event System.Action OnAdCompleted;
    public event System.Action OnAdSkipped;
    public event System.Action<string> OnAdFailed;

    private bool _isShowing;
    private const float StubDelay = 2f;

    private void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
        DontDestroyOnLoad(gameObject);
    }

    public void ShowInterstitial()
    {
        if (_isShowing) return;
        StartCoroutine(_ShowAdCoroutine());
    }

    private IEnumerator _ShowAdCoroutine()
    {
        _isShowing = true;
        Debug.Log("AdManager: [STUB] Showing interstitial ad...");
        yield return new WaitForSeconds(StubDelay);
        _isShowing = false;
        Debug.Log("AdManager: [STUB] Ad completed");
        OnAdCompleted?.Invoke();
    }

    public bool IsAdAvailable() => true;
}
