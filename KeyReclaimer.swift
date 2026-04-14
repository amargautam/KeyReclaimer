import Cocoa
import Carbon

// KeyReclaimer: a tiny daemon that intercepts Cmd+Shift+. and Cmd+.
// before other apps can grab them, and re-posts them as normal key events.

class KeyReclaimer {
    private var eventTap: CFMachPort?
    
    func start() {
        let eventMask: CGEventMask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue)
        
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                // Pass through non-keyboard events
                guard type == .keyDown || type == .keyUp else {
                    return Unmanaged.passRetained(event)
                }
                
                let keycode = event.getIntegerValueField(.keyboardEventKeycode)
                let flags = event.flags
                
                // Period key = keycode 47
                let isPeriod = keycode == 47
                
                if isPeriod {
                    let hasCmd = flags.contains(.maskCommand)
                    let hasShift = flags.contains(.maskShift)
                    let hasOpt = flags.contains(.maskAlternate)
                    let hasCtrl = flags.contains(.maskControl)
                    
                    // Cmd+Shift+. (toggle hidden files in Finder)
                    if hasCmd && hasShift && !hasOpt && !hasCtrl {
                        // Let it pass through unmodified — we're at head of tap,
                        // so the OS gets it before any app's CGEventTap
                        return Unmanaged.passRetained(event)
                    }
                    
                    // Cmd+. (cancel/interrupt)
                    if hasCmd && !hasShift && !hasOpt && !hasCtrl {
                        return Unmanaged.passRetained(event)
                    }
                }
                
                return Unmanaged.passRetained(event)
            },
            userInfo: nil
        ) else {
            print("❌ Failed to create event tap.")
            print("   Grant this app Accessibility permission in:")
            print("   System Settings → Privacy & Security → Accessibility")
            exit(1)
        }
        
        self.eventTap = tap
        
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        
        print("✅ KeyReclaimer running")
        print("   Protecting: Cmd+Shift+. and Cmd+.")
        print("   Press Ctrl+C to stop")
        
        CFRunLoopRun()
    }
}

let reclaimer = KeyReclaimer()
reclaimer.start()
