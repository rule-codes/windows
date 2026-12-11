#if os(Windows)

    extension Windows.Kernel.IO {

        @frozen public enum Write {}
    }

    extension Windows.Kernel.IO.Write {

        public typealias Error = Microsoft.Windows.`32`.Kernel.IO.Write.Error
    }

    extension Windows.Kernel.IO.Write {

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as the system call reads it; the Span forms below need no pointer.
        public static func write(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) -> Cardinal {
            unsafe try Microsoft.Windows.`32`.Kernel.IO.Write.write(descriptor, from: buffer)
        }

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as the system call reads it; the Span forms below need no pointer.
        public static func pwrite(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) -> Cardinal {
            unsafe try Microsoft.Windows.`32`.Kernel.IO.Write.pwrite(descriptor, from: buffer, at: offset)
        }

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as the system call reads it; the Span forms below need no pointer.
        public static func all(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) {
            var written = 0
            while written < buffer.count {
                let remaining = unsafe UnsafeRawBufferPointer(rebasing: buffer[written...])
                let count = Int(clamping: unsafe try write(descriptor, from: remaining))
                if count == 0 {
                    throw Microsoft.Windows.`32`.Kernel.IO.Write.Error(code: .ERROR_WRITE_FAULT)
                }
                written += count
            }
        }
    }

    extension Windows.Kernel.IO.Write {

        @inlinable
        public static func write(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from span: Swift.Span<Byte>
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) -> Cardinal {
            try span.withUnsafeBytes { buffer throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) in
                unsafe try write(descriptor, from: buffer)
            }
        }

        @inlinable
        public static func pwrite(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from span: Swift.Span<Byte>,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) -> Cardinal {
            try span.withUnsafeBytes { buffer throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) in
                unsafe try pwrite(descriptor, from: buffer, at: offset)
            }
        }

        @inlinable
        public static func all(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            from span: Swift.Span<Byte>
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) {
            try span.withUnsafeBytes { buffer throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) in
                unsafe try all(descriptor, from: buffer)
            }
        }
    }

#endif
