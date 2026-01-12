import AVFoundation
import Foundation

@MainActor
final class CameraModel: NSObject, ObservableObject {
    let session = AVCaptureSession()

    @Published var statusText: String = "Starting…"
    @Published var frameCount: Int = 0

    private let sessionQueue = DispatchQueue(label: "EchoFind.Camera.SessionQueue")
    private let videoOutputQueue = DispatchQueue(label: "EchoFind.Camera.VideoOutputQueue")

    private var isConfigured = false
    private var lastFrameUpdate = CACurrentMediaTime()

    func start() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.configureIfNeeded()
            guard self.session.inputs.isEmpty == false else { return }

            self.session.startRunning()
            Task { @MainActor in
                self.statusText = self.session.isRunning ? "Camera running" : "Camera not running"
            }
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.session.stopRunning()
            Task { @MainActor in
                self.statusText = "Stopped"
            }
        }
    }

    private func configureIfNeeded() {
        guard !isConfigured else { return }
        isConfigured = true

        // Permission
        let auth = AVCaptureDevice.authorizationStatus(for: .video)
        if auth == .notDetermined {
            let sema = DispatchSemaphore(value: 0)
            AVCaptureDevice.requestAccess(for: .video) { _ in sema.signal() }
            sema.wait()
        }

        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else {
            Task { @MainActor in
                self.statusText = "Camera permission denied. Enable it in Settings."
            }
            return
        }

        session.beginConfiguration()
        session.sessionPreset = .high

        // Input
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            session.commitConfiguration()
            Task { @MainActor in self.statusText = "Back camera not found." }
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) {
                session.addInput(input)
            } else {
                Task { @MainActor in self.statusText = "Cannot add camera input." }
            }
        } catch {
            Task { @MainActor in self.statusText = "Camera input error: \(error.localizedDescription)" }
        }

        // Video output (frames)
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)
        ]
        output.setSampleBufferDelegate(self, queue: videoOutputQueue)

        if session.canAddOutput(output) {
            session.addOutput(output)
        } else {
            Task { @MainActor in self.statusText = "Cannot add video output." }
        }

        // Set orientation (best effort)
        if let connection = output.connection(with: .video) {
            connection.videoOrientation = .portrait
        }

        session.commitConfiguration()
    }
}

// MARK: - Frame Delegate
extension CameraModel: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(_ output: AVCaptureOutput,
                                  didOutput sampleBuffer: CMSampleBuffer,
                                  from connection: AVCaptureConnection) {
        // Throttle UI updates so we don't spam the main thread
        let now = CACurrentMediaTime()
        if now - lastFrameUpdate < 0.1 { return } // update ~10x/sec
        lastFrameUpdate = now

        Task { @MainActor in
            self.frameCount += 1
        }
    }
}
