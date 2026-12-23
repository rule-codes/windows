#if os(Windows)

    extension Windows.Kernel.IO {

        @frozen public enum Write {}
    }

    extension Windows.Kernel.IO.Write {

        public typealias Error = Microsoft.Windows32.Kernel.IO.Write.Error
    }

    extension Windows.Kernel.IO.Write {

        @inlinable
        @unsafe
        public static func write(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer
        ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) -> Cardinal {
            try Microsoft.Windows32.Kernel.IO.Write.write(
                descriptor,
                from: unsafe RawSpan(_unsafeBytes: buffer)
            )
        }

        @inlinable
        @unsafe
        public static func pwrite(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer,
            at offset: Microsoft.Windows32.Kernel.File.Offset
        ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) -> Cardinal {
            try Microsoft.Windows32.Kernel.IO.Write.pwrite(
                descriptor,
                from: unsafe RawSpan(_unsafeBytes: buffer),
                at: offset
            )
        }

        @inlinable
        @unsafe
        public static func all(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from buffer: UnsafeRawBufferPointer
        ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) {
            var written = 0
            while written < buffer.count {
                let remaining = unsafe UnsafeRawBufferPointer(rebasing: buffer[written...])
                let count = Int(clamping: unsafe try write(descriptor, from: remaining))
                if count == 0 {
                    throw Microsoft.Windows32.Kernel.IO.Write.Error(code: .ERROR_WRITE_FAULT)
                }
                written += count
            }
        }
    }

    extension Windows.Kernel.IO.Write {

        @inlinable
        public static func write(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from span: Swift.Span<Byte>
        ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) -> Cardinal {
            try span.withUnsafeBytes { buffer throws(Microsoft.Windows32.Kernel.IO.Write.Error) in
                unsafe try write(descriptor, from: buffer)
            }
        }

        @inlinable
        public static func pwrite(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from span: Swift.Span<Byte>,
            at offset: Microsoft.Windows32.Kernel.File.Offset
        ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) -> Cardinal {
            try span.withUnsafeBytes { buffer throws(Microsoft.Windows32.Kernel.IO.Write.Error) in
                unsafe try pwrite(descriptor, from: buffer, at: offset)
            }
        }

        @inlinable
        public static func all(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor,
            from span: Swift.Span<Byte>
        ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) {
            try span.withUnsafeBytes { buffer throws(Microsoft.Windows32.Kernel.IO.Write.Error) in
                unsafe try all(descriptor, from: buffer)
            }
        }
    }

#endif
