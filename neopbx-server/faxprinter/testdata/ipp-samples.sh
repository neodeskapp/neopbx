#!/bin/sh
# Writes the sample documents ipptool's ipp-1.1.test and ipp-everywhere.test
# print into the current folder, from CUPS's test page with Ghostscript:
# the PWG raster pages of the kinds the fax printer takes (300 dpi, black_1,
# sgray_8 and srgb_8) for real, the others as stand-ins (the tests skip them
# because the printer does not offer them, but ipptool wants the files).
#
#   cd "$(mktemp -d)" && sh apps/desktop/tools/ipp-samples.sh /usr/share/cups/ipptool/*.test
set -eu
page=/usr/share/cups/data/default-testpage.pdf
gs="gs -q -dNOPAUSE -dBATCH -dSAFER"

$gs -sDEVICE=jpeg -r100 -dLastPage=1 -o color.jpg "$page"
$gs -sDEVICE=jpeggray -r100 -dLastPage=1 -o gray.jpg "$page"
for size in a4 letter; do
	$gs -sDEVICE=pdfwrite -sPAPERSIZE=$size -dFIXEDMEDIA -dPDFFitPage -o "document-$size.pdf" "$page"
	$gs -sDEVICE=ps2write -sPAPERSIZE=$size -dFIXEDMEDIA -o "document-$size.ps" "$page"
done

grep -h '^[[:space:]]*FILE[[:space:]]' "$@" | awk '{print $2}' | grep '^pwg-raster-samples-' | sort -u |
	while read -r f; do
		mkdir -p "$(dirname "$f")"
		dpi=$(echo "$f" | sed -n 's#^pwg-raster-samples-\([0-9]*\)dpi/.*#\1#p')
		kind=$(echo "$f" | cut -d/ -f2)
		case "$f" in *letter*) paper=letter ;; *4x6*) paper=4x6 ;; *) paper=a4 ;; esac
		case "$kind" in
		black-1) opts="-dcupsColorSpace=3 -dcupsBitsPerColor=1" ;;
		sgray-8) opts="-dcupsColorSpace=18 -dcupsBitsPerColor=8" ;;
		srgb-8) opts="-dcupsColorSpace=19 -dcupsBitsPerColor=8" ;;
		*) opts="" ;;
		esac
		if [ "$dpi" = 300 ] && [ -n "$opts" ]; then
			if [ "$paper" = 4x6 ]; then media="-dDEVICEWIDTHPOINTS=288 -dDEVICEHEIGHTPOINTS=432"; else media="-sPAPERSIZE=$paper"; fi
			# shellcheck disable=SC2086
			$gs -sDEVICE=pwgraster -r300 $opts $media -dFIXEDMEDIA -dPDFFitPage -dLastPage=2 -o "$f" "$page"
		else
			cp color.jpg "$f"
		fi
	done
