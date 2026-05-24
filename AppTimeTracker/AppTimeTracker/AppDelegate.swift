import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var mainWindow: NSWindow!
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        
        setupStatusItem()
        setupPopover()
        setupMainWindow()
        
        _ = AppMonitorService.shared
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "clock", accessibilityDescription: "App Time Tracker")
            button.imagePosition = .imageLeft
            button.action = #selector(togglePopover(_:))
        }
    }
    
    private func setupPopover() {
        popover = NSPopover()
        popover.contentSize = NSSize(width: 250, height: 200)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: MenuBarView())
    }
    
    private func setupMainWindow() {
        mainWindow = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 700),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        mainWindow.title = "应用使用追踪"
        mainWindow.center()
        mainWindow.isReleasedWhenClosed = false
        mainWindow.contentView = NSHostingView(rootView: MainView())
        mainWindow.delegate = self
        mainWindow.setContentSize(NSSize(width: 600, height: 700))
    }
    
    @objc private func togglePopover(_ sender: AnyObject?) {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(sender)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
    
    func showMainWindow() {
        popover.performClose(nil)
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            NSApp.setActivationPolicy(.regular)
            
            if self.mainWindow.isMiniaturized {
                self.mainWindow.deminiaturize(nil)
            }
            
            self.mainWindow.orderFrontRegardless()
            self.mainWindow.makeKey()
            
            NSApp.activate(ignoringOtherApps: true)
        }
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        AppMonitorService.shared.stopMonitoring()
    }
    
    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}
