using UnityEngine;
using UnityEngine.EventSystems;

namespace DeadZone.Stage1
{
    /// <summary>
    /// Simple drag zone. Left zone moves; right zone controls camera.
    /// </summary>
    public sealed class VirtualJoystick : MonoBehaviour, IPointerDownHandler, IDragHandler, IPointerUpHandler
    {
        private PlayerMotor motor;
        private bool lookZone;
        private Vector2 lastPosition;

        public void Initialize(PlayerMotor target, bool isLookZone)
        {
            motor = target;
            lookZone = isLookZone;
        }

        public void OnPointerDown(PointerEventData eventData)
        {
            lastPosition = eventData.position;
            UpdateInput(eventData);
        }

        public void OnDrag(PointerEventData eventData) => UpdateInput(eventData);

        public void OnPointerUp(PointerEventData eventData)
        {
            if (motor == null) return;
            if (lookZone) motor.SetLookInput(Vector2.zero);
            else motor.SetMoveInput(Vector2.zero);
        }

        private void UpdateInput(PointerEventData eventData)
        {
            if (motor == null) return;
            Vector2 delta = (eventData.position - lastPosition) / 90f;
            lastPosition = eventData.position;
            if (lookZone) motor.SetLookInput(delta);
            else motor.SetMoveInput(delta);
        }
    }
}
