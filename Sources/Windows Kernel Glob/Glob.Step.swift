#if Glob && os(Windows)
    internal import Glob
    internal import Path

    extension Glob {

        enum Step {
            case match(segment: Int, path: Path, depth: Int)
            case descend(segment: Int, path: Path, depth: Int)
        }
    }
#endif
