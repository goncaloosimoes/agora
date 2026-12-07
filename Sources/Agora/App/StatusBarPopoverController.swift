import AppKit
import Observation
import QuartzCore
import SwiftUI

@MainActor
@Observable
final class PopoverPresentationModel {
    var isPresented = false
    var resetPanelToken = 0
}

@MainActor
final class StatusBarPopoverController: NSObject, NSWindowDelegate {
    private static let panelSize = NSSize(width: 360, height: 478)
    private static let menuBarGap: CGFloat = 6
    private static let entranceOffsetY: CGFloat = 8
    private static let exitOffsetY: CGFloat = 6

    private let viewModel: TimerViewModel
    private let presentationModel = PopoverPresentationModel()
    private let statusItem: NSStatusItem
    private let panel: AgoraPanel

    private var isShowing = false
    private var transitionGeneration = 0
    private var currentTargetFrame = NSRect(origin: .zero, size: panelSize)
    private var outsideClickMonitor: Any?
    private var defaultsObserverTask: Task<Void, Never>?

    init(viewModel: TimerViewModel) {
        self.viewModel = viewModel
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.panel = AgoraPanel(
            contentRect: NSRect(origin: .zero, size: Self.panelSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        super.init()

        configureStatusItem()
        configurePanel()
    }

    @objc private func togglePopover(_ sender: Any?) {
        if isShowing {
            hide()
        } else {
            show()
        }
    }

    func show() {
        guard !isShowing else { return }

        isShowing = true
        transitionGeneration += 1
        let generation = transitionGeneration

        viewModel.refreshCurrentDate()
        currentTargetFrame = resolvedPanelFrame()
        startOutsideClickMonitor()

        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            presentationModel.isPresented = true
            panel.setFrame(currentTargetFrame, display: true)
            panel.alphaValue = 1
            panel.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let startFrame = currentTargetFrame.offsetBy(dx: 0, dy: Self.entranceOffsetY)
        presentationModel.isPresented = false
        panel.setFrame(startFrame, display: true)
        panel.alphaValue = 0
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        DispatchQueue.main.async { [weak self] in
            guard let self, self.transitionGeneration == generation, self.isShowing else { return }

            withAnimation(AgoraTheme.Motion.entrance) {
                self.presentationModel.isPresented = true
            }

            NSAnimationContext.runAnimationGroup { context in
                context.duration = AgoraTheme.Motion.entranceDuration
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)
                self.panel.animator().alphaValue = 1
                self.panel.animator().setFrame(self.currentTargetFrame, display: true)
            }
        }
    }

    func hide() {
        guard isShowing else { return }

        isShowing = false
        transitionGeneration += 1
        let generation = transitionGeneration

        stopOutsideClickMonitor()

        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            panel.orderOut(nil)
            presentationModel.isPresented = false
            presentationModel.resetPanelToken += 1
            return
        }

        let exitFrame = currentTargetFrame.offsetBy(dx: 0, dy: Self.exitOffsetY)

        withAnimation(AgoraTheme.Motion.exit) {
            presentationModel.isPresented = false
        }

        NSAnimationContext.runAnimationGroup(
            { context in
                context.duration = AgoraTheme.Motion.exitDuration
                context.timingFunction = CAMediaTimingFunction(name: .easeIn)
                panel.animator().alphaValue = 0
                panel.animator().setFrame(exitFrame, display: true)
            },
            completionHandler: { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self, self.transitionGeneration == generation, !self.isShowing else { return }
                    self.panel.orderOut(nil)
                    self.presentationModel.resetPanelToken += 1
                }
            }
        )
    }

    nonisolated func windowDidResignKey(_ notification: Notification) {
        Task { @MainActor [weak self] in
            guard let self, self.isShowing else { return }
            guard !self.isMouseInsideStatusButton() else { return }
            self.hide()
        }
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else { return }

        button.target = self
        button.action = #selector(togglePopover(_:))
        button.sendAction(on: [.leftMouseDown, .rightMouseDown])

        let symbolConfig = NSImage.SymbolConfiguration(pointSize: 12.5, weight: .medium)
        let icon = NSImage(systemSymbolName: "timer", accessibilityDescription: "Agora")?
            .withSymbolConfiguration(symbolConfig)
        icon?.isTemplate = true

        button.image = icon
        button.imageHugsTitle = true
        button.setAccessibilityLabel("Agora")

        observeTimerForStatusBar()
        observeMenuBarPreference()
    }

    private func observeTimerForStatusBar() {
        withObservationTracking {
            _ = viewModel.formattedRemaining
            _ = viewModel.session
            updateStatusButton()
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.observeTimerForStatusBar()
            }
        }
    }

    private func observeMenuBarPreference() {
        defaultsObserverTask?.cancel()
        defaultsObserverTask = Task { @MainActor [weak self] in
            for await _ in NotificationCenter.default.notifications(named: UserDefaults.didChangeNotification) {
                guard let self else { break }
                self.updateStatusButton()
            }
        }
    }

    private func updateStatusButton() {
        guard let button = statusItem.button else { return }

        let showsTime = UserDefaults.standard.object(forKey: PreferenceKey.showsTimeInMenuBar) as? Bool ?? true

        if showsTime {
            let attributes: [NSAttributedString.Key: Any] = [
                .font: NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .medium)
            ]
            button.imagePosition = .imageLeft
            button.attributedTitle = NSAttributedString(
                string: " \(viewModel.formattedRemaining)",
                attributes: attributes
            )
        } else {
            button.imagePosition = .imageOnly
            button.attributedTitle = NSAttributedString(string: "")
        }

        button.setAccessibilityValue("\(viewModel.session.title), \(viewModel.formattedRemaining) remaining")
    }

    private func configurePanel() {
        panel.delegate = self
        panel.isFloatingPanel = true
        panel.level = .popUpMenu
        panel.collectionBehavior = [.transient, .moveToActiveSpace, .fullScreenAuxiliary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isMovable = false
        panel.hidesOnDeactivate = false
        panel.animationBehavior = .none
        panel.onEscape = { [weak self] in
            self?.hide()
        }

        let rootView = TimerPopoverView(
            viewModel: viewModel,
            presentationModel: presentationModel
        )
        let hostingController = NSHostingController(rootView: rootView)
        hostingController.view.wantsLayer = true
        hostingController.view.layer?.backgroundColor = NSColor.clear.cgColor
        panel.contentViewController = hostingController
    }

    private func resolvedPanelFrame() -> NSRect {
        guard let button = statusItem.button,
              let buttonWindow = button.window else {
            return NSRect(origin: .zero, size: Self.panelSize)
        }

        let buttonFrameInWindow = button.convert(button.bounds, to: nil)
        let buttonScreenFrame = buttonWindow.convertToScreen(buttonFrameInWindow)
        let targetScreen = buttonWindow.screen ?? NSScreen.main
        let visibleFrame = targetScreen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        let centeredX = buttonScreenFrame.midX - Self.panelSize.width / 2
        let minX = visibleFrame.minX + 8
        let maxX = max(minX, visibleFrame.maxX - Self.panelSize.width - 8)
        let clampedX = min(max(centeredX, minX), maxX)
        let originY = buttonScreenFrame.minY - Self.panelSize.height - Self.menuBarGap

        return NSRect(origin: NSPoint(x: clampedX, y: originY), size: Self.panelSize)
    }

    private func startOutsideClickMonitor() {
        stopOutsideClickMonitor()

        outsideClickMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isShowing else { return }
                guard !self.isMouseInsideStatusButton() else { return }
                self.hide()
            }
        }
    }

    private func stopOutsideClickMonitor() {
        if let outsideClickMonitor {
            NSEvent.removeMonitor(outsideClickMonitor)
            self.outsideClickMonitor = nil
        }
    }

    private func isMouseInsideStatusButton() -> Bool {
        guard let button = statusItem.button,
              let buttonWindow = button.window else {
            return false
        }

        let buttonFrameInWindow = button.convert(button.bounds, to: nil)
        let buttonScreenFrame = buttonWindow.convertToScreen(buttonFrameInWindow)
        return buttonScreenFrame.contains(NSEvent.mouseLocation)
    }
}

private final class AgoraPanel: NSPanel {
    var onEscape: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) {
        onEscape?()
    }
}
