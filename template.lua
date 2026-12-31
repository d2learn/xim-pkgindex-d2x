

-- d2x common template (appended by pkgindex-build.lua)

package.type = "courses"
-- config() puts the course into the directory the command was given in, and
-- installs there what the course's project declares (xlings 2026.12.31.1).
package.hook_access = {"user"}
package.xpm = {
    windows = { ["latest"] = { url = package.repo .. ".git" } },
    linux = { ["latest"] = { url = package.repo .. ".git" } },
    macosx = { ["latest"] = { url = package.repo .. ".git" } },
}

import("xim.libxpkg.pkginfo")
import("xim.libxpkg.system")
import("xim.libxpkg.log")

-- NOTE: system.rundir() depends on _RUNTIME which is only available
-- inside hook functions (injected before each hook call), so we must
-- NOT call it at top-level / module-load time.

local projectdir = path.filename(package.repo)

local function d2x_projectdir()
    return path.join(system.rundir(), package.name)
end

function installed()
    return os.isdir(d2x_projectdir())
end

function install()
    os.cp(projectdir, pkginfo.install_dir())
    os.tryrm(projectdir)
    return true
end

function config()
    local dest = d2x_projectdir()
    if os.isdir(dest) then
        log.warn("Course '%s' is already installed at '%s', skipping config", package.name, dest)
        return true
    end
    os.cp(path.join(pkginfo.install_dir(), projectdir), dest)
    os.cd(dest)
    system.exec("xlings install")
    return true
end

function uninstall()
    -- TODO: system.rundir() return '' when called from uninstall hook, so we can't reliably find the installed course dir to remove it.
    --os.tryrm(d2x_projectdir())
    return true
end
