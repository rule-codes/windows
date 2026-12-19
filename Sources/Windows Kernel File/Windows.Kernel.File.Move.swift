#if os(Windows)

    extension Windows.Kernel.File {

        @frozen public enum Move {}
    }

    extension Windows.Kernel.File.Move {

        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Move.Error
    }

    extension Windows.Kernel.File.Move {

        @inlinable
        public static func move(
            from oldPath: borrowing Path.Borrowed,
            to newPath: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.File.Move.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Move.move(from: oldPath, to: newPath)
        }

        @unsafe
        @inlinable
        public static func move(
            from oldPath: UnsafePointer<Path.Char>,
            to newPath: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows.`32`.Kernel.File.Move.Error) {
            try unsafe Microsoft.Windows.`32`.Kernel.File.Move.move(from: oldPath, to: newPath, options: .replaceExisting)
        }
    }

#endif
