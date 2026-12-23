# 3D Models

Third-party 3D models used by the project footprints, for 3D viewing and STEP export only. They are **not** covered by the project's **CERN-OHL-S v2** license.

| File | Part | Source | License |
| :--- | :--- | :----- | :------ |
| [`Module_WeAct_BluePill_Plus_SWD.step`](Module_WeAct_BluePill_Plus_SWD.step) | WeAct Studio BluePill Plus | Modified from the model in [WeActStudio/BluePill-Plus](https://github.com/WeActStudio/BluePill-Plus) (`HDK/`): origin moved to pin 1 and board recolored (2026) | [GPL-3.0](LICENSE-GPL-3.0.txt), © WeAct Studio |
| `RJ45_Ninigi_GE.step` (not included) | CKMTW R-RJ45R10P-B000 (LCSC [C386758](https://www.lcsc.com/product-detail/C386758.html)), RJ45 8P8C shielded jack | EasyEDA/LCSC 3D model | [EasyEDA Terms](https://easyeda.com/page/legal): personal, non-commercial use; no redistribution |

The RJ45 footprint is KiCad's `RJ45_Ninigi_GE`, copied into the project library because KiCad ships no 3D model for it. The CKMTW jack has the same dimensions and fits that footprint, so its model stands in for it.

The RJ45 model is not in the repository. Download it with `just models`, which runs [easyeda2kicad](https://github.com/uPesy/easyeda2kicad.py) and saves it here as `RJ45_Ninigi_GE.step`. Without it, the jacks show no 3D body.
