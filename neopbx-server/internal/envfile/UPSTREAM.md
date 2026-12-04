# Upstream

Written new for NeoPBX. NeoDesk reads its env file with `console/serverinfo` (ParseEnvLines, EnvValue, MergeEnv) at commit 48f6d3f3d; this package keeps those dotenv rules (quotes, escapes in double quotes, " #" comments, set variables win) in one small package. New compared with NeoDesk: settings a new release adds are appended as commented-out lines, so the file documents them without changing what is set.
