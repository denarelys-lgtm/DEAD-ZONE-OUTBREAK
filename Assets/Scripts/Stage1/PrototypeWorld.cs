using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace DeadZone.Stage1
{
    public sealed class PrototypeWorld : MonoBehaviour
    {
        private void Start()
        {
            Application.targetFrameRate = 60;
            Screen.orientation = ScreenOrientation.LandscapeLeft;
            QualitySettings.vSyncCount = 0;

            CreateLighting();
            CreateFloor();
            var player = CreatePlayer();
            CreateCameras(player.transform);
            CreateUI(player);
        }

        private static void CreateLighting()
        {
            var lightObject = new GameObject("Sun");
            var light = lightObject.AddComponent<Light>();
            light.type = LightType.Directional;
            light.intensity = 1.15f;
            lightObject.transform.rotation = Quaternion.Euler(50f, -35f, 0f);
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = new Color(0.32f, 0.34f, 0.36f);
        }

        private static void CreateFloor()
        {
            var floor = GameObject.CreatePrimitive(PrimitiveType.Plane);
            floor.name = "Prototype Ground";
            floor.transform.localScale = new Vector3(12f, 1f, 12f);
            floor.GetComponent<Renderer>().material = MakeMaterial(new Color(0.19f, 0.22f, 0.20f));
        }

        private static PlayerMotor CreatePlayer()
        {
            var player = new GameObject("Player");
            player.transform.position = new Vector3(0f, 1.1f, 0f);

            var capsule = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            capsule.name = "Placeholder Survivor";
            capsule.transform.SetParent(player.transform, false);
            capsule.transform.localPosition = new Vector3(0f, 0f, 0f);
            capsule.GetComponent<Collider>().enabled = false;
            capsule.GetComponent<Renderer>().material = MakeMaterial(new Color(0.22f, 0.28f, 0.32f));

            var controller = player.AddComponent<CharacterController>();
            controller.height = 1.8f;
            controller.radius = 0.35f;
            controller.center = Vector3.zero;

            var motor = player.AddComponent<PlayerMotor>();
            return motor;
        }

        private static void CreateCameras(Transform player)
        {
            var rig = player.gameObject.AddComponent<CameraRig>();
            var first = new GameObject("First Person Camera").AddComponent<Camera>();
            first.transform.SetParent(player, false);
            first.transform.localPosition = new Vector3(0f, 0.55f, 0.12f);
            first.nearClipPlane = 0.05f;

            var third = new GameObject("Third Person Camera").AddComponent<Camera>();
            third.transform.SetParent(player, false);
            third.transform.localPosition = new Vector3(0f, 1.1f, -3.4f);
            third.transform.localRotation = Quaternion.Euler(12f, 0f, 0f);
            third.nearClipPlane = 0.05f;

            rig.Configure(first, third);
        }

        private static void CreateUI(PlayerMotor motor)
        {
            if (Object.FindFirstObjectByType<EventSystem>() == null)
            {
                var eventSystem = new GameObject("EventSystem");
                eventSystem.AddComponent<EventSystem>();
                eventSystem.AddComponent<StandaloneInputModule>();
            }

            var canvasObject = new GameObject("HUD Canvas", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            var canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920, 1080);
            scaler.matchWidthOrHeight = 0.5f;

            AddLabel(canvas.transform, "DEAD ZONE: OUTBREAK", new Vector2(0f, 1f), new Vector2(30f, -28f), new Vector2(700f, 70f), 34, TextAnchor.UpperLeft);
            AddLabel(canvas.transform, "PROTOTYPE 0.1  |  MOVE: LEFT  |  LOOK: RIGHT  |  CAMERA: BUTTON", new Vector2(0f, 1f), new Vector2(30f, -85f), new Vector2(1100f, 45f), 18, TextAnchor.UpperLeft);

            var joystick = CreatePad(canvas.transform, "MOVE", new Vector2(0f, 0f), new Vector2(190f, 180f));
            joystick.gameObject.AddComponent<VirtualJoystick>().Initialize(motor, false);

            var look = CreatePad(canvas.transform, "LOOK", new Vector2(1f, 0f), new Vector2(-260f, 180f));
            look.gameObject.AddComponent<VirtualJoystick>().Initialize(motor, true);

            var cameraButton = CreateButton(canvas.transform, "CAMERA", new Vector2(1f, 1f), new Vector2(-150f, -80f), new Vector2(220f, 90f));
            cameraButton.onClick.AddListener(() => motor.ToggleCamera());
        }

        private static Image CreatePad(Transform parent, string text, Vector2 anchor, Vector2 offset)
        {
            var go = new GameObject(text + " Touch Zone", typeof(Image));
            go.transform.SetParent(parent, false);
            var rect = go.GetComponent<RectTransform>();
            rect.anchorMin = anchor;
            rect.anchorMax = anchor;
            rect.pivot = new Vector2(anchor.x, 0f);
            rect.anchoredPosition = offset;
            rect.sizeDelta = new Vector2(220f, 220f);
            var img = go.GetComponent<Image>();
            img.color = new Color(0.08f, 0.10f, 0.12f, 0.30f);
            img.raycastTarget = true;
            AddLabel(go.transform, text, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(200f, 50f), 22, TextAnchor.MiddleCenter);
            return img;
        }

        private static Button CreateButton(Transform parent, string text, Vector2 anchor, Vector2 offset, Vector2 size)
        {
            var go = new GameObject(text + " Button", typeof(Image), typeof(Button));
            go.transform.SetParent(parent, false);
            var rect = go.GetComponent<RectTransform>();
            rect.anchorMin = anchor;
            rect.anchorMax = anchor;
            rect.pivot = new Vector2(1f, 1f);
            rect.anchoredPosition = offset;
            rect.sizeDelta = size;
            go.GetComponent<Image>().color = new Color(0.55f, 0.12f, 0.10f, 0.90f);
            AddLabel(go.transform, text, new Vector2(0.5f, 0.5f), Vector2.zero, size, 22, TextAnchor.MiddleCenter);
            return go.GetComponent<Button>();
        }

        private static Text AddLabel(Transform parent, string value, Vector2 anchor, Vector2 offset, Vector2 size, int fontSize, TextAnchor alignment)
        {
            var go = new GameObject(value + " Label", typeof(Text));
            go.transform.SetParent(parent, false);
            var rect = go.GetComponent<RectTransform>();
            rect.anchorMin = anchor;
            rect.anchorMax = anchor;
            rect.pivot = new Vector2(anchor.x, anchor.y);
            rect.anchoredPosition = offset;
            rect.sizeDelta = size;
            var text = go.GetComponent<Text>();
            text.text = value;
            text.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
            text.fontSize = fontSize;
            text.alignment = alignment;
            text.color = Color.white;
            text.raycastTarget = false;
            return text;
        }

        private static Material MakeMaterial(Color color)
        {
            var shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            var material = new Material(shader);
            material.color = color;
            return material;
        }
    }
}
