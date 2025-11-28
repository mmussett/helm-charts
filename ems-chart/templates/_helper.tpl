# Copyright (c) 2023 Cloud Software Group, Inc. All Rights Reserved. Confidential and Proprietary.

{{- define "deploymentName" -}}
{{- .Values.deploymentName | default "emsserver" -}}
{{- end }}

{{- define "name" -}}
{{- .Release.Name | default "emsserver" -}}
{{- end }}

{{- define "version" -}}
{{- .Chart.AppVersion -}}
{{- end }}

{{- define "labels" -}}
app.kubernetes.io/name: {{ template "deploymentName" . }}
app.kubernetes.io/instance: {{ template "name" . }}
app.kubernetes.io/version: {{ template "version" . }}
app.kubernetes.io/component: {{ template "name" . }}
app.kubernetes.io/part-of: {{ template "name" . }}
{{- end }}
