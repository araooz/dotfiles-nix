#!/usr/bin/env nix-shell
#!nix-shell -i bash -p ntfs3g dosfstools exfatprogs e2fsprogs
# Repara y monta un USB desenchufado sin expulsar.
# Uso: ./reparar-usb.sh [sda]   (sin argumento, pregunta cuál)
set -euo pipefail

DISCO="${1:-}"
if [[ -z "$DISCO" ]]; then
	echo "Discos USB conectados:"
	lsblk -dno NAME,SIZE,MODEL,TRAN | awk '$NF=="usb"'
	read -rp "Disco a reparar (ej. sda): " DISCO
fi
DISCO="/dev/${DISCO#/dev/}"

# Protección: solo actuar sobre discos USB, nunca sobre el disco interno
if [[ "$(lsblk -dno TRAN "$DISCO")" != "usb" ]]; then
	echo "ERROR: $DISCO no es un disco USB. Abortando." >&2
	exit 1
fi

lsblk -lnpo NAME,FSTYPE,LABEL,TYPE "$DISCO" | awk '$NF=="part"' |
	while read -r PART FS LABEL _; do
		echo "== $PART ($FS, ${LABEL:-sin etiqueta}) =="
		udisksctl unmount -b "$PART" &>/dev/null || true

		case "$FS" in
		ntfs) sudo "$(command -v ntfsfix)" -d "$PART" ;;
		vfat) sudo "$(command -v fsck.vfat)" -a "$PART" || true ;;
		exfat) sudo "$(command -v fsck.exfat)" -y "$PART" || true ;;
		ext*) sudo "$(command -v e2fsck)" -p "$PART" || true ;;
		*)
			echo "Tipo '$FS' no soportado, se omite."
			continue
			;;
		esac

		udisksctl mount -b "$PART" || echo "No se pudo montar $PART"
	done

echo "Listo."
