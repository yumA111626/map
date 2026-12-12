//
//  CameraPermissionController.swift
//  map
// 本ファイルはカメラの権限についてまとめたファイルです

import AVFoundation
import Observation

/// カメラ権限の確認と要求を管理します。
@MainActor
@Observable
final class CameraPermissionController {
    /// 現在のカメラ権限状態です。
    private(set) var state: CameraPermissionState = .unknown

    /// 現在の権限を確認し、未確認の場合はユーザーへ許可を要求します。
    func prepareCameraAccess() async {
        guard state != .requesting else {
            return
        }

        let authorizationStatus =
            AVCaptureDevice.authorizationStatus(for: .video)

        state = CameraPermissionState(
            authorizationStatus: authorizationStatus
        )

        guard authorizationStatus == .notDetermined else {
            return
        }

        state = .requesting

        await AVCaptureDevice.requestAccess(for: .video)

        refreshPermissionState()
    }

    /// 設定アプリなどで変更された可能性がある権限状態を再取得します。
    func refreshPermissionState() {
        let authorizationStatus =
            AVCaptureDevice.authorizationStatus(for: .video)

        state = CameraPermissionState(
            authorizationStatus: authorizationStatus
        )
    }
}
