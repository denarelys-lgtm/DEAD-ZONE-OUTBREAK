using UnityEngine;

namespace DeadZone.Stage1
{
    public static class Bootstrap
    {
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void CreatePrototype()
        {
            if (Object.FindFirstObjectByType<PrototypeWorld>() != null) return;
            var root = new GameObject("DEAD ZONE - Prototype World");
            root.AddComponent<PrototypeWorld>();
        }
    }
}
