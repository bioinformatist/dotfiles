# Mac mini

The Mac provides a standalone local LLM through a standard API. Manage durable
host and service configuration declaratively with Nix, nix-darwin, and Home
Manager. Keep personal model services in this host's configuration rather than
shared upstream profiles such as `ai-serving`.

The intended power policy is continuous system wakefulness. Electricity cost
does not constrain selection. Display sleep is compatible with this policy;
system sleep, wake-on-request experiments, and an additional always-on LAN
gateway are outside the chosen service design. This supersedes earlier research
guidance that preserved automatic system sleep; verify deployed configuration
separately from the intended policy.

First consider engines with native Apple Silicon acceleration and effective
use of unified memory. Choose the model, quantized artifact, and engine together:
prefer the strongest practical model capability within this machine's memory,
then optimize speed on its supported Apple backend. Use existing measurements,
upstream documentation, community results, and architecture analysis to make a concrete delivery
decision. Distinguish measured results from deployment estimates. Engine
language is not a selection criterion; experimental and proprietary runtimes
are acceptable when suitable.

Prioritize a working business integration and adjust from actual usage.
The previous comparative experiment matrix is stopped. Do not resume it or
expand benchmarking without a new user request. After deployment is authorized,
perform the basic checks needed to connect the API; investigate further when
an observed business failure calls for it.

Valuation capability belongs to the complete workflow: the user's domain
skills, tools, data, and model. Those skills are not yet written. Bare-model
financial questions cannot accept or reject that future workflow, and their
scores must not become a prerequisite for providing the inference API.

Keep model identity separate from download location. Prefer mainland-accessible
sources such as ModelScope when suitable, pin inference artifacts and verify
their integrity, and label unverified mirrors honestly. Preserve useful prior
evidence and record changed decisions in the research issue rather than
requiring a new research project before each delivery.

When the Mac cannot reach foreign artifact hosts, the user authorizes downloading
the same pinned artifacts on the controller, verifying their recorded hashes,
and transferring them over SSH into the Mac's Nix store or deployment cache.
Use this recovery without asking again. Preserve artifact identity and existing
repository URLs, transports in durable configuration, and proxy boundaries.

Keep inference services on loopback. Store API credentials in access-controlled
runtime files outside Git and the Nix store, and pass file paths to services so
plaintext does not enter launchd plists or process arguments. Use the caller
platform's native secret store, such as Cloudflare Worker Secrets; do not deploy
the repository's Age identity to API clients. Any future Internet-facing route
must terminate HTTPS before forwarding to the local API and must retain API-key
authentication; DDNS only provides naming and is not a security layer.
