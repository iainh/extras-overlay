# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-group

DESCRIPTION="Group for 1Password's browser integration, SSH agent and CLI unlock"
KEYWORDS="~amd64 ~arm64"

# 1Password's desktop app reads the GID of each process that connects to
# it and rejects any whose GID is below 1000, logging "invalid group
# attempted to connect"; it only then compares the GID against this group.
# The acct-group eclass always runs groupadd --system, which allocates a
# GID below 1000, so a dynamic (-1) GID makes the app reject its own
# browser and CLI helpers. Pin a fixed GID in the regular range, above
# GID_MAX (60000) and below systemd's dynamic-user range (61184), and
# enforce it so a collision fails the merge loudly instead of silently
# falling back to a system GID.
ACCT_GROUP_ID=60128
ACCT_GROUP_ENFORCE_ID=1
