using UnityEngine;

namespace DeadZone.Stage1
{
    public sealed class CameraRig : MonoBehaviour
    {
        private Camera first;
        private Camera third;
        private bool firstPerson;

        public void Configure(Camera firstPersonCamera, Camera thirdPersonCamera)
        {
            first = firstPersonCamera;
            third = thirdPersonCamera;
            firstPerson = false;
            Apply();
        }

        private void LateUpdate()
        {
            var motor = GetComponent<PlayerMotor>();
            if (motor != null) motor.ApplyPitch(first != null ? first.transform : null, third != null ? third.transform : null);
        }

        public void Toggle()
        {
            firstPerson = !firstPerson;
            Apply();
        }

        private void Apply()
        {
            if (first != null) first.gameObject.SetActive(firstPerson);
            if (third != null) third.gameObject.SetActive(!firstPerson);
        }
    }
}
