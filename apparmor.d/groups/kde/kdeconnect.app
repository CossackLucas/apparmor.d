# apparmor.d - Full set of apparmor profiles
# Copyright (C) 2026 Łukasz Kozak <lakis.kozak@gmail.com>
# SPDX-License-Identifier: GPL-2.0-only

abi <abi/5.0>,

include <tunables/global>

@{exec_path} = @{bin}/kdeconnect-app
profile kdeconnect.app @{exec_path} flags=(attach_disconnected,mediate_deleted) {
  include <abstractions/base>
  include <abstractions/bus/system/org.freedesktop.UDisks2>
  include <abstractions/common/kde>
  include <abstractions/disks-read>
  include <abstractions/kde-globals-write>
  include <abstractions/network/netlink>
  include <abstractions/ssl_certs>

  signal send set=term peer=kioworker,

  @{exec_path} mr,

  @{bin}/net      rPUx,
  @{bin}/testparm rPUx,

  #aa:exec kioworker

  /usr/share/kdeconnect/{,*} r,
  /usr/share/thumbnailers/{,*} r,

  /etc/fstab r,

  / r,
  @{bin}/ r,

  owner @{HOME}/ r,
  owner @{HOME}/**/ r,

  owner @{user_cache_dirs}/kcrash-metadata/kdeconnect-app.@{hex32}.@{int}.ini w,
  owner @{user_cache_dirs}/kdeconnect.daemon/kdeconnect/albumart/*.jpg r,

  owner @{user_config_dirs}/kdeconnect/@{hex32}/ w,
  owner @{user_config_dirs}/kdeconnect/@{hex32}/#@{int} rw,
  owner @{user_config_dirs}/kdeconnect/@{hex32}/config@{atomic} rwlk -> @{user_config_dirs}/kdeconnect/@{hex32}/#@{int},
  owner @{user_config_dirs}/kdeconnect/@{hex32}/kdeconnect_runcommand/config r,
  owner @{user_config_dirs}/kdeconnect/@{hex32}/kdeconnect_shareinputdevices/#@{int} rw,
  owner @{user_config_dirs}/kdeconnect/* r,

  owner @{user_share_dirs}/user-places.xbel r,

  owner @{run}/user/@{uid}/#@{int} rw,
  owner @{run}/user/@{uid}/kdeconnect.app@{rand6}.@{int}.kioworker.socket rwl -> @{run}/user/@{uid}/#@{int},

  @{sys}/bus/ r,
  @{sys}/bus/usb/devices/ r,

        @{PROC}/sys/kernel/random/boot_id r,
  owner @{PROC}/@{pid}/mountinfo r,
  owner @{PROC}/@{pid}/task/@{tid}/comm w,

  /dev/tty r,

  include if exists <local/kdeconnect.app>
}

# vim:syntax=apparmor
