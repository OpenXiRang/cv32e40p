<div align="center">

<h1>cv32e40p</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-2E3440?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-SV-4C6A92?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>PULP's RV32 core with the CORE-V extensions, taken as a black box.</sub>

</div>

<hr>

<h3>Configuration</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Knob</small></th><th align="center" valign="middle"><small>Default</small></th><th align="center" valign="middle"><small>Type / Domain</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>corevPulp</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 1]</code></small></td><td align="center" valign="middle"><small>Parameter corevPulp</small></td></tr>
<tr><td align="center" valign="middle"><small><code>corevCluster</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 1]</code></small></td><td align="center" valign="middle"><small>Parameter corevCluster</small></td></tr>
<tr><td align="center" valign="middle"><small><code>fpu</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 1]</code></small></td><td align="center" valign="middle"><small>Parameter fpu</small></td></tr>
<tr><td align="center" valign="middle"><small><code>fpuAddmulLat</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 2]</code></small></td><td align="center" valign="middle"><small>Parameter fpuAddmulLat</small></td></tr>
<tr><td align="center" valign="middle"><small><code>fpuOthersLat</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 2]</code></small></td><td align="center" valign="middle"><small>Parameter fpuOthersLat</small></td></tr>
<tr><td align="center" valign="middle"><small><code>zfinx</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 1]</code></small></td><td align="center" valign="middle"><small>Parameter zfinx</small></td></tr>
<tr><td align="center" valign="middle"><small><code>numMhpmcounters</code></small></td><td align="center" valign="middle"><small><code>1</code></small></td><td align="center" valign="middle"><small><code>[0, 29]</code></small></td><td align="center" valign="middle"><small>Parameter numMhpmcounters</small></td></tr>
</table>
</div>

<hr>

<h3>Usage</h3>

```console
$ ran lint cv32e40p
$ ran test cv32e40p
$ ran export cv32e40p -f rdl
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
