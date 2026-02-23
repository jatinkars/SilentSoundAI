import Foundation
import AVFoundation
import Combine
import CoreVideo

final class CameraManager: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {

    enum CameraPosition: String, CaseIterable, Identifiable {
        case back = "Back"
        case front = "Front"
        var id: String { rawValue }
    }

    @Published var isRunning: Bool = false
    @Published var permissionDenied: Bool = false

    let session = AVCaptureSession()

    var onFrame: ((CVPixelBuffer) -> Void)?

    private var lastForwardTime: TimeInterval = 0
    var targetFPS: Double = 10

    private let sessionQueue = DispatchQueue(label: "camera.session.queue")
    private let videoQueue  = DispatchQueue(label: "camera.video.queue")

    private var videoOutput = AVCaptureVideoDataOutput()
    private var currentPosition: AVCaptureDevice.Position = .back

    func start(position: CameraPosition = .back) {
        #if targetEnvironment(simulator)
        DispatchQueue.main.async { self.isRunning = false }
        return
        #else
        let pos: AVCaptureDevice.Position = (position == .front) ? .front : .back
        currentPosition = pos

        checkPermission { [weak self] granted in
            guard let self else { return }
            if !granted {
                DispatchQueue.main.async { self.permissionDenied = true }
                return
            }

            self.sessionQueue.async {
                self.configureSession(position: pos)
                if !self.session.isRunning {
                    self.session.startRunning()
                    DispatchQueue.main.async { self.isRunning = true }
                }
            }
        }
        #endif
    }

    func stop() {
        #if targetEnvironment(simulator)
        return
        #else
        sessionQueue.async {
            if self.session.isRunning {
                self.session.stopRunning()
                DispatchQueue.main.async { self.isRunning = false }
            }
        }
        #endif
    }

    func switchCamera(to position: CameraPosition) {
        #if targetEnvironment(simulator)
        return
        #else
        let newPos: AVCaptureDevice.Position = (position == .front) ? .front : .back
        guard newPos != currentPosition else { return }
        currentPosition = newPos

        sessionQueue.async {
            self.reconfigureInput(position: newPos)
        }
        #endif
    }

    private func checkPermission(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in completion(granted) }
        default:
            completion(false)
        }
    }

    private func configureSession(position: AVCaptureDevice.Position) {
        session.beginConfiguration()
        session.sessionPreset = .hd1280x720

        session.inputs.forEach { session.removeInput($0) }
        session.outputs.forEach { session.removeOutput($0) }

        guard let device = cameraDevice(for: position),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            session.commitConfiguration()
            return
        }
        session.addInput(input)

        videoOutput = AVCaptureVideoDataOutput()
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        videoOutput.setSampleBufferDelegate(self, queue: videoQueue)

        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
        }

        session.commitConfiguration()
    }

    private func reconfigureInput(position: AVCaptureDevice.Position) {
        session.beginConfiguration()
        session.inputs.forEach { session.removeInput($0) }

        guard let device = cameraDevice(for: position),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            session.commitConfiguration()
            return
        }
        session.addInput(input)
        session.commitConfiguration()
    }

    private func cameraDevice(for position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera],
            mediaType: .video,
            position: position
        ).devices.first
    }

    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let now = Date().timeIntervalSinceReferenceDate
        let interval = 1.0 / max(targetFPS, 1.0)
        guard (now - lastForwardTime) >= interval else { return }
        lastForwardTime = now

        onFrame?(pixelBuffer)
    }
}
