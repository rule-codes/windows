#if os(Windows)

    extension Windows.Kernel.IO {

        @frozen public enum Read {}
    }

    extension Windows.Kernel.IO.Read {

        public typealias Error = Microsoft.Windows.`32`.Kernel.IO.Read.Error
    }

    extension Windows.Kernel.IO.Read {

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as the system call fills it; the Span forms below need no pointer.
        public static func read(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Read.Error) -> Cardinal {
            unsafe try Microsoft.Windows.`32`.Kernel.IO.Read.read(descriptor, into: buffer)
        }

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as the system call fills it; the Span forms below need no pointer.
        public static func pread(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Read.Error) -> Cardinal {
            unsafe try Microsoft.Windows.`32`.Kernel.IO.Read.pread(descriptor, into: buffer, at: offset)
        }

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as the system call fills it; the Span forms below need no pointer.
        public static func all(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Read.Error) -> Cardinal {
            var totalRead = 0
            while totalRead < buffer.count {
                let remaining = unsafe UnsafeMutableRawBufferPointer(rebasing: buffer[totalRead...])
                let count = Int(clamping: unsafe try read(descriptor, into: remaining))
                if count == 0 {
                    break
                }
                totalRead += count
            }
            return Cardinal(UInt(totalRead))
        }
    }

    extension Windows.Kernel.IO.Read {

        @inlinable
        public static func read(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into output: inout Span<Byte>.Output
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Read.Error) -> Cardinal {
            try Microsoft.Windows.`32`.Kernel.IO.Read.read(descriptor, into: &output)
        }

        @inlinable
        public static func read(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into span: inout Span<Byte>.Mutable
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Read.Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Microsoft.Windows.`32`.Kernel.IO.Read.Error) -> Cardinal in
                unsafe try read(descriptor, into: buffer)
            }
        }

        @inlinable
        public static func pread(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into span: inout Span<Byte>.Mutable,
            at offset: Microsoft.Windows.`32`.Kernel.File.Offset
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Read.Error) -> Cardinal {
            try span.withUnsafeMutableBytes {
                (buffer: UnsafeMutableRawBufferPointer) throws(Microsoft.Windows.`32`.Kernel.IO.Read.Error) -> Cardinal in
                unsafe try pread(descriptor, into: buffer, at: offset)
            }
        }
    }

#endif
