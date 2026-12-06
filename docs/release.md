# Release process

Ext releases are **Jeno repositories only**. Publishing goes to the immutable
repository on GitHub Pages and to the release tarball; ext does not publish to
Maven Central. CI never signs Maven artifacts and never deploys to Central:
the tag workflow builds with Jeno, publishes `gh-pages`, smoke-consumes the
Pages repository and creates the GitHub release.

1. **Verify** — build core at the matching tag, then the whole ext tree:

   ```bash
   cd ../freeway && ./build.sh
   cd ../freeway-ext && ./build.sh
   ```

   The Maven compatibility build stays available and does not sign or deploy:

   ```bash
   mvn -B clean verify
   mvn -B -DskipTests install
   mvn -f benchmark/pom.xml verify
   mvn -f demo/registry-server/pom.xml verify
   ```

2. **Changelog and release notes** — move the `Unreleased` section into a
   dated `## <version>` section, add `docs/releases/release-notes-<version>.md`,
   and update the POM, `<freeway.version>` and every module's `jeno.toml` to the
   release version. The release gate checks that they agree.

3. **Commit and tag**:

   ```bash
   git commit -m "release: <version>"
   git tag -a "v<version>" -m "Freeway Ext <version>"
   git push origin main
   git push origin "v<version>"
   ```

4. **Tag workflow** — the `release Jeno repository` job runs after the Maven,
   Jeno and docs jobs. It builds core and ext with Jeno, packages the offline
   repository, publishes `gh-pages`, runs `ci/smoke-consume.sh` against the
   Pages URL, and creates the GitHub release with
   `freeway-ext-repo-<version>.tar.gz` + sha256.

   The first release needs Pages enabled for `gh-pages / (root)`; later
   releases only add immutable module/version directories.

5. **Verify** — check the module index and a descriptor on Pages, for example:

   ```text
   https://dzb.github.io/freeway-ext/freeway-http-jetty/index.jeno.toml
   https://dzb.github.io/freeway-ext/freeway-http-jetty/<version>/freeway-http-jetty-<version>.jeno.toml
   ```

   The site root has no landing page, so `/` returns 404; the module paths are
   the repository API.

6. **Benchmark archive** — when the release includes performance claims, run
   the suite with the report written into the repo:

   ```bash
   mvn -f benchmark/pom.xml exec:java \
     -Dexec.mainClass=com.jujin.freeway.bench.BenchApp \
     -Dexec.args="suite --engines=... --output=docs/benchmark-<version>.md"
   ```
