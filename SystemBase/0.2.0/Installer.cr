class Target < ISM::SemiVirtualSoftware

    module Default
        Directories = ["/dev","/proc","/sys","/run","/boot","/home","/mnt","/opt","/srv","/etc/opt",
                "/etc/sysconfig","/lib/firmware","/lib/locale","/media/floppy","/media/cdrom",
                "/usr/share/color","/usr/share/dict","/usr/share/locale",
                "/usr/share/man1","/usr/share/man2","/usr/share/man3",
                "/usr/share/man4","/usr/share/man5","/usr/share/man6","/usr/share/man7",
                "/usr/share/man8","/usr/share/misc","/usr/share/terminfo","/usr/share/zoneinfo",
                "/var/cache","/var/mail","/var/opt","/var/spool","/var/lib/color","/var/log",
                "/var/lib/misc","/var/lib/locate","/root","/tmp","/var/tmp"]

        EmptyFiles = ["/var/log/btmp","/var/log/lastlog","/var/log/faillog","/var/log/wtmp"]
    end

    def prepareInstallation
        super

        if option(name: "Pass1")
            createDirectory(path: "#{stagedPath}etc")
            createDirectory(path: "#{stagedPath}var/log/ism")
            createDirectory(path: "#{stagedPath}usr/bin")
            createDirectory(path: "#{stagedPath}usr/sbin")
            createDirectory(path: "#{stagingPath}#{sourcesPath}")
            createDirectory(path: "#{stagingPath}#{toolsPath}")

            createDirectory(path: "#{stagedPath}usr/lib64")

            if option(name: "Multilib")
                createDirectory(path: "#{stagedPath}usr/lib32")
                createDirectory(path: "#{stagedPath}usr/libx32")
            end

            lsbReleaseData = <<-CODE
            DISTRIB_ID="#{systemId}"
            DISTRIB_RELEASE="#{systemRelease}"
            DISTRIB_CODENAME="#{systemCodeName}"
            DISTRIB_DESCRIPTION="#{systemDescription}"
            CODE
            writeFile(path: "#{stagedPath}etc/lsb-release",data: lsbReleaseData)

            osReleaseData = <<-CODE
            NAME="#{systemName}"
            VERSION="#{systemVersion}"
            ID="#{systemId}"
            VERSION_ID="#{systemVersionId}"
            PRETTY_NAME="#{systemFullName}"
            ANSI_COLOR="#{systemAnsiColor}"
            CPE_NAME="#{systemCpeName}"
            HOME_URL="#{systemHomeUrl}"
            SUPPORT_URL="#{systemSupportUrl}"
            BUG_REPORT_URL="#{systemBugReportUrl}"
            PRIVACY_POLICY_URL="#{systemPrivacyPolicyUrl}"
            BUILD_ID="#{systemBuildId}"
            VARIANT="#{systemVariant}"
            VARIANT_ID="#{systemVariantId}"
            CODE
            writeFile(path: "#{stagedPath}etc/os-release",data: osReleaseData)

            createSymlink(   target: "usr/bin",
                        path:   "#{stagedPath}/bin",
                        type:   :symbolicLink)

            createSymlink(   target: "usr/sbin",
                        path:   "#{stagedPath}/sbin",
                        type:   :symbolicLink)

            createSymlink(   target: "usr/lib",
                        path:   "#{stagedPath}/lib",
                        type:   :symbolicLink)

            createSymlink(   target: "lib64",
                        path:   "#{stagedPath}/usr/lib",
                        type:   :symbolicLink)

            createSymlink(   target: "usr/lib64",
                        path:   "#{stagedPath}/lib64",
                        type:   :symbolicLink)

            if option(name: "Multilib")
                createSymlink(   target: "usr/lib32",
                            path:   "#{stagedPath}/lib32",
                            type:   :symbolicLink)
                createSymlink(   target: "usr/libx32",
                            path:   "#{stagedPath}/libx32",
                            type:   :symbolicLink)
            end

            Default::Directories.each do |dir|
                createDirectory(path: "#{stagedPath}#{dir}")
            end

            hostsData = <<-CODE
            127.0.0.1  localhost $(hostname)
            ::1        localhost
            CODE
            writeFile(path: "#{stagedPath}etc/hosts",data: hostsData)

            Default::EmptyFiles.each do |file|
                createFile(path: "#{stagedPath}#{file}")
            end

            createSymlink(   target: "/run",
                        path:   "#{stagedPath}var/run",
                        type:   :symbolicLinkByOverwrite)

            createSymlink(   target: "/run/lock",
                        path:   "#{stagedPath}var/lock",
                        type:   :symbolicLinkByOverwrite)

            createSymlink(   target: "/proc/self/mounts",
                        path:   "#{stagedPath}etc/mtab",
                        type:   :symbolicLink)
        end

    end

    def deploy
        super

        if option(name: "Pass2")
            prepareChrootFileSystem
        end

        if !passEnabled
            recordCrossToolchainAsFullyBuilt
        end

    end

end
