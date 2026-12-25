# Changelog

All notable changes to this project will be documented in this file.

## [1.1.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v1.0.0...kkapsca-skills-v1.1.0) (2026-12-08)


### Features

* **bootstrap:** ship the tested scanner with the PR validation template ([04aaacd](https://github.com/KapsCa/kkapsca-skills/commit/04aaacda839c2ba408f3b53f0aca9c86256033b8))
* **ci:** close the four host-path gate evasions and test the scanner ([f19cc18](https://github.com/KapsCa/kkapsca-skills/commit/f19cc18641c414430337b0aa7cf77a7fabcc0458))
* **ci:** test the host-path scanner and close four evasions ([d00f479](https://github.com/KapsCa/kkapsca-skills/commit/d00f4797f585c85a83e0bed2485bee0644f47dbb))


### Bug Fixes

* **ci:** address the three review findings on the host-path gate ([3c83398](https://github.com/KapsCa/kkapsca-skills/commit/3c833988a4ab802a428d1e0b23aca9269746d690))
* **security:** harden the CodeQL guard and the gitleaks example, document the rollout result ([#164](https://github.com/KapsCa/kkapsca-skills/issues/164)) ([9c39875](https://github.com/KapsCa/kkapsca-skills/commit/9c39875ca9adfdff9dc2ac1aed7f3f4a1145fd5d))

## [1.0.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.16.0...kkapsca-skills-v1.0.0) (2026-11-11)


### ⚠ BREAKING CHANGES

* **skills:** install-wsl.sh and install-windows.ps1 no longer ship here: this repo is now scoped to skills only. Both moved to the environment repo with their runbooks, so anyone relying on the old one-liner has to run the script from that checkout.

### Miscellaneous Chores

* **skills:** stop shipping the machine provisioners ([ef98d3b](https://github.com/KapsCa/kkapsca-skills/commit/ef98d3bc9c41d123070314810e1ddbb59281e3aa))

## [0.16.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.15.0...kkapsca-skills-v0.16.0) (2026-11-11)


### Features

* **skills:** ship the hardened PR validation baseline and unify the brand ([6805c40](https://github.com/KapsCa/kkapsca-skills/commit/6805c408ba51fed9e506403841b54dc2e9e051d3))

## [0.15.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.14.0...kkapsca-skills-v0.15.0) (2026-11-11)


### Features

* **skills:** publish the security-audit skill core ([1af7103](https://github.com/KapsCa/kkapsca-skills/commit/1af71034e65fa7e87e63f54433b5399e231f175a))
* **skills:** publish the security-audit skill core ([b7ecfc5](https://github.com/KapsCa/kkapsca-skills/commit/b7ecfc58796a6559d6dacf4c0d40de77150e01a1))

## [0.14.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.13.0...kkapsca-skills-v0.14.0) (2026-11-06)


### Features

* **brand:** single-banner header fragment (no duplicated isotipo) ([#140](https://github.com/KapsCa/kkapsca-skills/issues/140)) ([df7f5cb](https://github.com/KapsCa/kkapsca-skills/commit/df7f5cbc8d6d33bb9beec8b5893582995a8c9db7))

## [0.13.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.12.0...kkapsca-skills-v0.13.0) (2026-11-06)


### Features

* **brand:** vendored KapsCa bundle + paso install_brand_assets ([76dc634](https://github.com/KapsCa/kkapsca-skills/commit/76dc6349ead127748167743cdedadf3bf7679bb7))

## [0.12.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.11.1...kkapsca-skills-v0.12.0) (2026-11-06)


### Features

* KapsCa brand header + vendored assets ([91ade6e](https://github.com/KapsCa/kkapsca-skills/commit/91ade6e554f0ab9b8016ad8e39d133bc00922f73))
* KapsCa brand header + vendored assets ([037ba5e](https://github.com/KapsCa/kkapsca-skills/commit/037ba5e30851c23550889f36f201a4d7421ee61b))

## [0.11.1](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.11.0...kkapsca-skills-v0.11.1) (2026-09-30)


### Bug Fixes

* **scripts:** put ~/.local/bin on PATH and give tailscale up its sudo ([b6fb46c](https://github.com/KapsCa/kkapsca-skills/commit/b6fb46c27d3eb7b5d0f54fc2ff6393662095766b))
* **scripts:** put ~/.local/bin on PATH and give tailscale up its sudo ([61cd34b](https://github.com/KapsCa/kkapsca-skills/commit/61cd34b63ed68b7550fe8063502b0d46cc719306))

## [0.11.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.10.0...kkapsca-skills-v0.11.0) (2026-09-30)


### Features

* **repo-bootstrap:** ship release-PR auto-merge in the baseline ([91cecb0](https://github.com/KapsCa/kkapsca-skills/commit/91cecb05895a29279967ffa5c36dcf20933693f9))
* **repo-bootstrap:** ship release-PR auto-merge in the baseline ([321d4ac](https://github.com/KapsCa/kkapsca-skills/commit/321d4aca7c503e97c7f3e3d751147fb17a50f71e))

## [0.10.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.9.1...kkapsca-skills-v0.10.0) (2026-09-30)


### Features

* **repo-bootstrap:** create the canonical labels during bootstrap ([e1330dd](https://github.com/KapsCa/kkapsca-skills/commit/e1330dd904bdb92794dd6700983f7f3107148543))
* **repo-bootstrap:** create the canonical labels during bootstrap ([ac49181](https://github.com/KapsCa/kkapsca-skills/commit/ac49181e9fd257f7d575442ad0590f48ef93dbf4))


### Bug Fixes

* **ci:** auto-merge the release PR instead of waiting for a click ([b92092e](https://github.com/KapsCa/kkapsca-skills/commit/b92092e244ff6e18d17f5536321a7d29aa9e9182))
* **ci:** auto-merge the release PR instead of waiting for a click ([7287058](https://github.com/KapsCa/kkapsca-skills/commit/728705819b8ab09d59025733b7f2bba90446c720))
* **ci:** pass --repo to the auto-merge command ([85e1e35](https://github.com/KapsCa/kkapsca-skills/commit/85e1e35344e298f59661a37495f9d7fc7be6157d))
* **ci:** pass --repo to the auto-merge command ([04adf61](https://github.com/KapsCa/kkapsca-skills/commit/04adf61549fb11ddacc8f947c788a7ab769e9003))
* **scripts:** stop the nvm step from looking hung, and say so when interrupted ([089ec0c](https://github.com/KapsCa/kkapsca-skills/commit/089ec0c26aaf6382cf358cd8e4b665c7207fa3b8))
* **scripts:** stop the nvm step from looking hung, and say so when interrupted ([3a9db03](https://github.com/KapsCa/kkapsca-skills/commit/3a9db03cd3354a5ffe829de3714ed08ee9809d9b))

## [0.9.1](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.9.0...kkapsca-skills-v0.9.1) (2026-09-29)


### Bug Fixes

* **scripts:** make the dry run honest on a fresh machine and drop the framework skills phase ([146e603](https://github.com/KapsCa/kkapsca-skills/commit/146e603a860030a61e0e9c9221f33834f7642306))
* **scripts:** make the dry run honest on a fresh machine and drop the framework skills phase ([aad3f03](https://github.com/KapsCa/kkapsca-skills/commit/aad3f0314c057e5dede4d85168e657c95538ecc7))

## [0.9.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.8.0...kkapsca-skills-v0.9.0) (2026-09-29)


### Features

* **scripts:** add Moshi and Tailscale phases to the WSL installer ([509000f](https://github.com/KapsCa/kkapsca-skills/commit/509000f02c6c9eda3f1bc8060891aa111fb688c8))
* **scripts:** add the WSL ecosystem installer with the Moshi phone path ([5b11df0](https://github.com/KapsCa/kkapsca-skills/commit/5b11df004288e58b840c1d145d24459e429dab55))
* **scripts:** add WSL ecosystem installer ([f1926f3](https://github.com/KapsCa/kkapsca-skills/commit/f1926f3418e0035e7e4b879f2d4615aee1beb831))


### Bug Fixes

* **scripts:** rename the verification counter to clear ShellCheck ([71c94e6](https://github.com/KapsCa/kkapsca-skills/commit/71c94e6a206eb618c486ccc3145ef72d46e0fccf))

## [0.8.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.7.1...kkapsca-skills-v0.8.0) (2026-09-26)


### Features

* **scripts:** instalador de una línea para cualquier agente, sin clonar ([f60d55f](https://github.com/KapsCa/kkapsca-skills/commit/f60d55f92ce2253e20fcc5a6ed277a8c4efcd0b4))
* **scripts:** one-line installer for any agent, without cloning ([c54460d](https://github.com/KapsCa/kkapsca-skills/commit/c54460db6a32a709bbe2a6ecb026741a74dbb682))


### Bug Fixes

* **skills:** repair the relative links broken when content moved into references ([c66ae0c](https://github.com/KapsCa/kkapsca-skills/commit/c66ae0cb6b4c08c667cfa745f4e908e792a96326))
* **skills:** reparar enlaces relativos rotos al mover contenido a references/ ([691f209](https://github.com/KapsCa/kkapsca-skills/commit/691f209d13a54b203fd39f8f66007cdeaa80ee4d))

## [0.7.1](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.7.0...kkapsca-skills-v0.7.1) (2026-09-26)


### Bug Fixes

* **skills:** higiene y coherencia tras la auditoría de las 12 skills ([1e06ef1](https://github.com/KapsCa/kkapsca-skills/commit/1e06ef1c9b22d4673880decac583dcc84b1c5ff2))
* **skills:** hygiene and coherence after the audit of the 12 skills ([36c5c66](https://github.com/KapsCa/kkapsca-skills/commit/36c5c66054ec4a7f6d8b8e2fc28412b2ba2f6f7f))

## [0.7.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.6.0...kkapsca-skills-v0.7.0) (2026-09-26)


### Features

* **repo-bootstrap:** add the security baseline templates ([03476f5](https://github.com/KapsCa/kkapsca-skills/commit/03476f5572692005dfcc0f58e8618a493f33db8b))
* **repo-bootstrap:** baseline de seguridad instalable (plantillas + instalador + docs) ([29f5c9b](https://github.com/KapsCa/kkapsca-skills/commit/29f5c9b233cb18ce4dc55a335c68fd5d3654b0ad))
* **repo-bootstrap:** install the security baseline from the installer ([8c0a6f8](https://github.com/KapsCa/kkapsca-skills/commit/8c0a6f856308bac1383c957f79fd715bfb5a386c))
* **scripts:** install the product pipeline for Pi as well ([bb21e7f](https://github.com/KapsCa/kkapsca-skills/commit/bb21e7f54a1bd6be3c659a9e1c387e92230e51a0))


### Bug Fixes

* **repo-bootstrap:** address shellcheck findings in the installer ([1bd62ba](https://github.com/KapsCa/kkapsca-skills/commit/1bd62ba570509da0f9b2504596b066f4177eb9d6))
* **repo-bootstrap:** only enable dependency ecosystems the repo has ([93ec2ff](https://github.com/KapsCa/kkapsca-skills/commit/93ec2ff15da12705e7e92ba8a8cbd779040cacc5))
* **repo-bootstrap:** stop clobbering project content, cover empty repos ([e613900](https://github.com/KapsCa/kkapsca-skills/commit/e6139000802ec8c3a377a4cf6eb7808d40195f13))
* **skills:** report conflicts instead of aborting the whole bootstrap ([b3954a6](https://github.com/KapsCa/kkapsca-skills/commit/b3954a68d3bc34289e8f496656a97a38db8e67b1))

## [0.6.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.5.0...kkapsca-skills-v0.6.0) (2026-09-19)


### Features

* **scripts:** add native Windows ecosystem installer ([374134c](https://github.com/KapsCa/kkapsca-skills/commit/374134cb94087ed1985de3fe33e39525a2927b21))
* **scripts:** instalador del ecosistema para Windows nativo ([58f3f84](https://github.com/KapsCa/kkapsca-skills/commit/58f3f8452ae31b271d2b635e49fed1f1e29cd39b))


### Bug Fixes

* **scripts:** delimit variables followed by a colon in installer messages ([c8c3919](https://github.com/KapsCa/kkapsca-skills/commit/c8c3919bf79517a76a991e9e82b6f41ca93b9b59))
* **scripts:** skip skill sources whose target is themselves ([f21da3d](https://github.com/KapsCa/kkapsca-skills/commit/f21da3d46d3da755c1e1bf32aaf561cf58060b18))

## [0.5.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.4.0...kkapsca-skills-v0.5.0) (2026-05-01)


### Features

* **skills:** add derived workflow helpers ([7f2363a](https://github.com/KapsCa/kkapsca-skills/commit/7f2363a0fff4b3b4939196b7a7ad6cbc218d6232))
* **skills:** add derived workflow helpers ([6bd1597](https://github.com/KapsCa/kkapsca-skills/commit/6bd1597266b789686ff5c514483436279a712e76))

## [0.4.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.3.0...kkapsca-skills-v0.4.0) (2026-04-29)


### Features

* add clone-friendly opencode bootstrap ([4d64fe2](https://github.com/KapsCa/kkapsca-skills/commit/4d64fe2d99c1ade300cb97796e718d2ec21aa929))

## [0.3.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.2.2...kkapsca-skills-v0.3.0) (2026-04-29)


### Features

* **skills:** align project pipeline with PMBOK lite ([7d2783d](https://github.com/KapsCa/kkapsca-skills/commit/7d2783d253ab722be8458acbe99b8417d6b3670d))
* **skills:** align project pipeline with PMBOK lite ([eb77c79](https://github.com/KapsCa/kkapsca-skills/commit/eb77c790cece67757dfb049abf15bcac1e19e1dd))

## [0.2.2](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.2.1...kkapsca-skills-v0.2.2) (2026-04-24)


### Bug Fixes

* **dev-skills:** quote curl -F args with brackets for ShellCheck ([cea9701](https://github.com/KapsCa/kkapsca-skills/commit/cea97019c59c6e8ff501809d29e9d782792003e7))

## [0.2.1](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.2.0...kkapsca-skills-v0.2.1) (2026-04-24)


### Bug Fixes

* quote curl -F args to satisfy shellcheck ([e19394a](https://github.com/KapsCa/kkapsca-skills/commit/e19394ab53c5df0d1545fec96afb904634de0758))

## [0.2.0](https://github.com/KapsCa/kkapsca-skills/compare/kkapsca-skills-v0.1.0...kkapsca-skills-v0.2.0) (2026-04-24)


### Features

* add personal flutter development skill ([07cd93d](https://github.com/KapsCa/kkapsca-skills/commit/07cd93de8b12eb80dfd0b7c6d34577e3bb54d14d))
* refine public skill pipeline guidance ([319b7d4](https://github.com/KapsCa/kkapsca-skills/commit/319b7d4bbdc922f2ba990828753d63a04f782007))
* **skills:** add repo bootstrap execution skill ([7ff817f](https://github.com/KapsCa/kkapsca-skills/commit/7ff817f96d35053105e4e3b0711a7312b7c3c908))
* **skills:** add repo bootstrap execution skill ([8f01b6e](https://github.com/KapsCa/kkapsca-skills/commit/8f01b6ee10e0e2becd7ebe2369df83d6c84c9ede))
* upgrade flutter skill to v2.1 with architectural guardrails ([7bf46f1](https://github.com/KapsCa/kkapsca-skills/commit/7bf46f123e874e084b2dda3cd7d9141aa3b5fa3d))
* v0.1.0 - project kickstart pipeline ([d40fe07](https://github.com/KapsCa/kkapsca-skills/commit/d40fe07461c270768afe56dbfe8d8b25895cbf4f))


### Bug Fixes

* add .gitignore and remove Zone.Identifier files ([13a5ae5](https://github.com/KapsCa/kkapsca-skills/commit/13a5ae5e9cb7469e67c866b9fa0648404a63e58b))

## [Unreleased]
