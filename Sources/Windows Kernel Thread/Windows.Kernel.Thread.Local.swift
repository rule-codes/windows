#if os(Windows)
    public import Microsoft_Windows_32_Kernel_Thread
    public import Windows

    extension Windows.Kernel.Thread {

        @safe
        public final class Local<Payload: AnyObject>: Sendable {
            @usableFromInline
            let _slot: Microsoft.Windows32.Kernel.Thread.Index

            @inlinable
            public init() throws(Windows.Kernel.Thread.Error) {
                _slot = try Microsoft.Windows32.Kernel.Thread.Index()
            }
        }
    }

    extension Windows.Kernel.Thread.Local {

        @inlinable
        public var value: Payload? {
            get {
                guard let opaque = unsafe _slot.value else { return nil }
                return unsafe Unmanaged<Payload>.fromOpaque(opaque).takeUnretainedValue()
            }
            set {
                let old = unsafe _slot.value
                unsafe _slot.value = newValue.map { unsafe Unmanaged.passRetained($0).toOpaque() }
                if let old = unsafe old {
                    unsafe Unmanaged<Payload>.fromOpaque(old).release()
                }
            }
        }
    }
#endif
