# Tambahkan biner AdaptixC2 (dari /opt) ke PATH
[ -d /opt/adaptixc2/usr/bin ] && case ":$PATH:" in *:/opt/adaptixc2/usr/bin:*) ;; *) PATH="$PATH:/opt/adaptixc2/usr/bin";; esac
