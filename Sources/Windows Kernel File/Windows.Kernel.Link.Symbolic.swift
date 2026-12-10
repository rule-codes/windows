#if os(Windows)

    extension Windows.Kernel.Link {

        @frozen public enum Symbolic {}
    }

    extension Windows.Kernel.Link.Symbolic {

        public typealias Error = Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error
    }

    extension Windows.Kernel.Link.Symbolic {

        @inlinable
        public static func create(
            target: borrowing Path.Borrowed,
            at linkPath: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) {
            try Microsoft.Windows.`32`.Kernel.Link.Symbolic.create(target: target, at: linkPath)
        }

        @inlinable
        public static func target<R: ~Copyable>(
            at path: borrowing Path.Borrowed,
            bytes body: (Swift.Span<Path.Char>) -> R
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) -> R {
            try Microsoft.Windows.`32`.Kernel.Link.Symbolic.withTargetBytes(at: path, body)
        }

        @inlinable
        public static func target<R: ~Copyable>(
            at path: borrowing Path.Borrowed,
            string body: (borrowing String::String.Borrowed) -> R
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) -> R {
            try Microsoft.Windows.`32`.Kernel.Link.Symbolic.withTarget(at: path, body)
        }

        @inlinable
        public static func target(
            at path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Symbolic.Error) -> String::String {
            try Microsoft.Windows.`32`.Kernel.Link.Symbolic.readTarget(at: path)
        }
    }

#endif
