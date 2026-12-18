using UnityEngine;

namespace DeadZone.Stage1
{
    [RequireComponent(typeof(CharacterController))]
    public sealed class PlayerMotor : MonoBehaviour
    {
        [SerializeField] private float moveSpeed = 3.8f;
        [SerializeField] private float gravity = -18f;
        private CharacterController controller;
        private Vector2 moveInput;
        private Vector2 lookInput;
        private float verticalSpeed;
        private float yaw;
        private float pitch;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
            yaw = transform.eulerAngles.y;
        }

        public void SetMoveInput(Vector2 value) => moveInput = Vector2.ClampMagnitude(value, 1f);
        public void SetLookInput(Vector2 value) => lookInput = Vector2.ClampMagnitude(value, 1f);

        private void Update()
        {
            // Keyboard fallback also supports Unity Editor testing.
            var keyboard = new Vector2(Input.GetAxisRaw("Horizontal"), Input.GetAxisRaw("Vertical"));
            Vector2 move = moveInput.sqrMagnitude > 0.001f ? moveInput : keyboard;
            yaw += lookInput.x * 110f * Time.deltaTime;
            pitch = Mathf.Clamp(pitch - lookInput.y * 85f * Time.deltaTime, -55f, 65f);
            lookInput = Vector2.zero;
            transform.rotation = Quaternion.Euler(0f, yaw, 0f);

            if (controller.isGrounded && verticalSpeed < 0f) verticalSpeed = -2f;
            verticalSpeed += gravity * Time.deltaTime;

            Vector3 direction = transform.right * move.x + transform.forward * move.y;
            Vector3 velocity = direction * moveSpeed;
            velocity.y = verticalSpeed;
            controller.Move(velocity * Time.deltaTime);
        }

        public float Pitch => pitch;
        public void ToggleCamera()
        {
            var rig = GetComponent<CameraRig>();
            if (rig != null) rig.Toggle();
        }

        public void ApplyPitch(Transform first, Transform third)
        {
            if (first != null) first.localRotation = Quaternion.Euler(pitch, 0f, 0f);
            if (third != null)
            {
                var e = third.localEulerAngles;
                third.localEulerAngles = new Vector3(pitch + 10f, e.y, e.z);
            }
        }
    }
}
