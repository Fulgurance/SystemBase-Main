class Target < ISM::SemiVirtualSoftware

    @@newDirs = ["/dev","/proc","/sys","/run","/boot","/home","/mnt","/opt","/srv","/etc/opt",
                "/etc/sysconfig","/lib/firmware","/lib/locale","/media/floppy","/media/cdrom",
                "/usr/share/color","/usr/share/dict","/usr/share/locale",
                "/usr/share/man1","/usr/share/man2","/usr/share/man3",
                "/usr/share/man4","/usr/share/man5","/usr/share/man6","/usr/share/man7",
                "/usr/share/man8","/usr/share/misc","/usr/share/terminfo","/usr/share/zoneinfo",
                "/var/cache","/var/mail","/var/opt","/var/spool","/var/lib/color","/var/log",
                "/var/lib/misc","/var/lib/locate","/root","/tmp","/var/tmp"]

    @@emptyFiles = ["/var/log/btmp","/var/log/lastlog","/var/log/faillog","/var/log/wtmp"]

    def prepareInstallation
        super

        if option("Pass1")
            makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}etc")
            makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}var/log/ism")
            makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/bin")
            makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/sbin")
            makeDirectory("#{builtSoftwareDirectoryPath}#{sourcesPath}")
            makeDirectory("#{builtSoftwareDirectoryPath}#{toolsPath}")

            makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/lib64")

            if option("Multilib")
                makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/lib32")
                makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/libx32")
            end

            lsbReleaseData = <<-CODE
            DISTRIB_ID="#{systemId}"
            DISTRIB_RELEASE="#{systemRelease}"
            DISTRIB_CODENAME="#{systemCodeName}"
            DISTRIB_DESCRIPTION="#{systemDescription}"
            CODE
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}etc/lsb-release",lsbReleaseData)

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
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}etc/os-release",osReleaseData)

            makeLink(   target: "usr/bin",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}/bin",
                        type:   :symbolicLink)

            makeLink(   target: "usr/sbin",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}/sbin",
                        type:   :symbolicLink)

            makeLink(   target: "usr/lib",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}/lib",
                        type:   :symbolicLink)

            makeLink(   target: "lib64",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}/usr/lib",
                        type:   :symbolicLink)

            makeLink(   target: "usr/lib64",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}/lib64",
                        type:   :symbolicLink)

            if option("Multilib")
                makeLink(   target: "usr/lib32",
                            path:   "#{builtSoftwareDirectoryPath}#{rootPath}/lib32",
                            type:   :symbolicLink)
                makeLink(   target: "usr/libx32",
                            path:   "#{builtSoftwareDirectoryPath}#{rootPath}/libx32",
                            type:   :symbolicLink)
            end

            @@newDirs.each do |dir|
                makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}#{dir}")
            end

            hostsData = <<-CODE
            127.0.0.1  localhost $(hostname)
            ::1        localhost
            CODE
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}etc/hosts",hostsData)

            @@emptyFiles.each do |file|
                generateEmptyFile("#{builtSoftwareDirectoryPath}#{rootPath}#{file}")
            end

            makeLink(   target: "/run",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}var/run",
                        type:   :symbolicLinkByOverwrite)

            makeLink(   target: "/run/lock",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}var/lock",
                        type:   :symbolicLinkByOverwrite)

            makeLink(   target: "/proc/self/mounts",
                        path:   "#{builtSoftwareDirectoryPath}#{rootPath}etc/mtab",
                        type:   :symbolicLink)
        end

    end

    def deploy
        super

        if option("Pass2")
            prepareChrootFileSystem
        end

        if !passEnabled
            recordCrossToolchainAsFullyBuilt
        end

    end

end
