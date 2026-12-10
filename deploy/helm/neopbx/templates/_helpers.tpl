{{- define "neopbx.name" -}}
{{- .Release.Name -}}
{{- end -}}

{{- define "neopbx.selector" -}}
app.kubernetes.io/name: neopbx
app.kubernetes.io/instance: {{ .Release.Name | quote }}
{{- end -}}

{{- define "neopbx.labels" -}}
{{ include "neopbx.selector" . }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
{{- end -}}

{{/* The first RTP port. The default before it left 10080 (10000 to 10999)
moves to 10082 by itself: browsers never send to port 10080. */}}
{{- define "neopbx.rtpStart" -}}
{{- if and (eq (int .Values.sip.rtpStart) 10000) (eq (int .Values.sip.rtpEnd) 10999) -}}
10082
{{- else -}}
{{- int .Values.sip.rtpStart -}}
{{- end -}}
{{- end -}}

{{- define "neopbx.validate" -}}
{{- $rtpStart := int (include "neopbx.rtpStart" .) -}}
{{- if ge $rtpStart (int .Values.sip.rtpEnd) -}}
  {{- fail "sip.rtpStart must be below sip.rtpEnd" -}}
{{- end -}}
{{- if and (le $rtpStart 10080) (ge (int .Values.sip.rtpEnd) 10080) -}}
  {{- fail "sip.rtpStart to sip.rtpEnd hold port 10080. Browsers never send to port 10080: start the range above it." -}}
{{- end -}}
{{- $tcp := list .Values.console.port .Values.sip.port .Values.sip.tlsPort 8088 -}}
{{- if .Values.console.https -}}
  {{- $tcp = append $tcp .Values.console.httpsPort -}}
  {{- if .Values.console.httpPort -}}
    {{- $tcp = append $tcp .Values.console.httpPort -}}
  {{- end -}}
{{- end -}}
{{- $ports := list -}}
{{- range $tcp -}}
  {{- $ports = append $ports (int .) -}}
{{- end -}}
{{- if ne (len $ports) (len (uniq $ports)) -}}
  {{- fail "use distinct ports for console HTTP/HTTPS, SIP, SIP TLS and loopback ARI (8088)" -}}
{{- end -}}
{{- if and (ge (int .Values.sip.port) (int .Values.sip.rtpStart)) (le (int .Values.sip.port) (int .Values.sip.rtpEnd)) -}}
  {{- fail "sip.port must be outside the RTP range" -}}
{{- end -}}
{{- if or (and (ge (int .Values.sip.port) 4000) (le (int .Values.sip.port) 4999)) (and (le (int .Values.sip.rtpStart) 4999) (ge (int .Values.sip.rtpEnd) 4000)) -}}
  {{- fail "SIP UDP and RTP must be outside the fixed T.38 fax range (4000-4999)" -}}
{{- end -}}
{{- if and .Values.ingress.enabled (or (not .Values.console.trustProxy) (eq .Values.console.trustProxy "off")) -}}
  {{- fail "set console.trustProxy to the Ingress controller's source addresses or CIDRs" -}}
{{- end -}}
{{- end -}}

{{- define "neopbx.asteriskMounts" -}}
- name: data
  mountPath: /etc/asterisk
  subPath: asterisk/etc
  readOnly: {{ .readOnly }}
- name: data
  mountPath: /var/spool/asterisk
  subPath: asterisk/spool
- name: data
  mountPath: /var/lib/asterisk
  subPath: asterisk/lib
- name: run
  mountPath: /run/asterisk
{{- end -}}
