# Ubuntu / GitHub Actions build

GitHub Actions automatically runs `.github/workflows/build.yml` on pushes and pull requests to `main`, or on demand from the Actions tab. The workflow installs Theos and its iOS SDK, builds a rootful package, and uploads the `.deb` as the `SiriGlow-rootful-deb` artifact. Rootful is Theos' default package mode; do not set `THEOS_PACKAGE_SCHEME = rootful` in the Makefile. The workflow explicitly clears that variable to override an old assignment.

GitHub does not automatically execute a root-level `.build.yml`; that file is only a short configuration note. The active GitHub Actions workflow must stay at `.github/workflows/build.yml`.

The workflow expects the Theos project files (including `Makefile`, `control`, and `Tweak.xm`) at the repository root. The Makefile should set a suitable iOS 12 deployment target and leave `THEOS_PACKAGE_SCHEME` unset for rootful packaging.
