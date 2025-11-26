# PassLibraryService
- Protocol-based adapter for PassKit to allow deterministic unit testing.
- `SecureElementPassProtocol` abstracts minimal pass surface.
- `RealSecureElementPass` wraps `PKSecureElementPass` to avoid direct conformance issues.
- `PassChecker` contains fast, synchronous evaluation logic for last-digit matching and watch provisionability.
- Unit tests provided; includes performance check ensuring `status` completes <100ms.
Author: Saurabh Tripathi (developer)
