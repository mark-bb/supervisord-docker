SUPER_CONF="$(find /etc/ -name 'supervisord.conf')"
SUPER_DIR="$(dirname "$(awk -F' *= *' '/^files *=/{print $2}' "${SUPER_CONF?}")")"
[ -d "${SUPER_DIR?}" ] || SUPER_DIR="$(dirname "${SUPER_CONF?}")/${SUPER_DIR?}"
