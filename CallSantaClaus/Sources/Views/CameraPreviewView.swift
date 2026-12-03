import SwiftUI
import AVFoundation

struct CameraPreviewView: UIViewRepresentable {
    var useFrontCamera: Bool

    func makeUIView(context: Context) -> CameraContainerView {
        let view = CameraContainerView()
        view.configureSession(useFront: useFrontCamera)
        return view
    }

    func updateUIView(_ uiView: CameraContainerView, context: Context) {
        uiView.switchCamera(useFront: useFrontCamera)
    }

    static func dismantleUIView(_ uiView: CameraContainerView, coordinator: ()) {
        uiView.stopSession()
    }
}

final class CameraContainerView: UIView {
    private let session = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var currentUseFront: Bool = true
    private let sessionQueue = DispatchQueue(label: "com.festive.santacall.camera")

    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }

    func configureSession(useFront: Bool) {
        currentUseFront = useFront
        let layer = self.layer as? AVCaptureVideoPreviewLayer
        layer?.session = session
        layer?.videoGravity = .resizeAspectFill
        previewLayer = layer

        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            self.session.beginConfiguration()
            self.session.sessionPreset = .medium

            let position: AVCaptureDevice.Position = useFront ? .front : .back
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
               let input = try? AVCaptureDeviceInput(device: device),
               self.session.canAddInput(input) {
                self.session.addInput(input)
            }
            self.session.commitConfiguration()
            self.session.startRunning()
        }
    }

    func switchCamera(useFront: Bool) {
        guard useFront != currentUseFront else { return }
        currentUseFront = useFront

        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            self.session.beginConfiguration()
            for input in self.session.inputs {
                self.session.removeInput(input)
            }
            let position: AVCaptureDevice.Position = useFront ? .front : .back
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
               let input = try? AVCaptureDeviceInput(device: device),
               self.session.canAddInput(input) {
                self.session.addInput(input)
            }
            self.session.commitConfiguration()
        }
    }

    func stopSession() {
        sessionQueue.async { [weak self] in
            if self?.session.isRunning == true {
                self?.session.stopRunning()
            }
        }
    }
}
