"""Settings, read once from the environment.

Nothing here has a default that weakens identity: the fake IAP verifier is
off unless MT_INSECURE_FAKE_IAP=1, and the server refuses to start with it on
Cloud Run (K_SERVICE is set there).
"""

from __future__ import annotations

import os
from dataclasses import dataclass, field


def _flag(name: str, default: bool = False) -> bool:
    raw = os.environ.get(name)
    if raw is None:
        return default
    return raw.strip().lower() in {"1", "true", "yes", "on"}


@dataclass(frozen=True)
class Features:
    """Money and write actions. Each one is off unless it is real and safe.

    The app reads these from /api/v1/me and hides the button when False.
    """

    portal: bool = True
    cancel: bool = True
    resume: bool = True
    renew: bool = True
    join: bool = True
    seat_request: bool = True
    seat_cancel: bool = True
    seat_resume: bool = True
    seat_portal: bool = True
    waitlist: bool = False
    minecraft_allow: bool = False
    rsvp: bool = False
    junta_decide: bool = False

    @classmethod
    def from_env(cls) -> "Features":
        values = {}
        for name in cls.__dataclass_fields__:
            default = getattr(cls, name)
            values[name] = _flag(f"MT_FEATURE_{name.upper()}", default)
        return cls(**values)

    def as_dict(self) -> dict[str, bool]:
        return {k: getattr(self, k) for k in self.__dataclass_fields__}


@dataclass(frozen=True)
class Settings:
    static_dir: str = "/srv/web"
    # `iap` (app.multitecua.com, web) or `firebase` (api.multitecua.com, the
    # phone apps). See identity.py. Anything else refuses to start.
    auth_mode: str = "iap"
    iap_audience: str = ""
    firebase_project_id: str = ""
    insecure_fake_iap: bool = False
    stripe_secret_key: str = ""
    # multitecua.com answers 404 for the JSON; GitHub raw serves it (200).
    events_url: str = (
        "https://raw.githubusercontent.com/Multitec-UA/MultiWeb/main/i18n/events.json"
    )
    events_fallback_url: str = ""
    public_base_url: str = "https://app.multitecua.com"
    features: Features = field(default_factory=Features)

    @classmethod
    def from_env(cls) -> "Settings":
        return cls(
            static_dir=os.environ.get("STATIC_DIR", "/srv/web"),
            auth_mode=os.environ.get("MT_AUTH_MODE", "iap").strip().lower() or "iap",
            iap_audience=os.environ.get("IAP_AUDIENCE", ""),
            firebase_project_id=os.environ.get("FIREBASE_PROJECT_ID", "").strip(),
            insecure_fake_iap=_flag("MT_INSECURE_FAKE_IAP"),
            stripe_secret_key=os.environ.get("STRIPE_SECRET_KEY", ""),
            events_url=os.environ.get("EVENTS_URL", cls.events_url),
            events_fallback_url=os.environ.get(
                "EVENTS_FALLBACK_URL", cls.events_fallback_url
            ),
            public_base_url=os.environ.get("PUBLIC_BASE_URL", cls.public_base_url),
            features=Features.from_env(),
        )

    def check(self) -> None:
        """Refuses unsafe combinations before serving anything."""
        if self.insecure_fake_iap and os.environ.get("K_SERVICE"):
            raise RuntimeError(
                "MT_INSECURE_FAKE_IAP is set on Cloud Run; refusing to start"
            )
        if self.auth_mode not in ("iap", "firebase"):
            raise RuntimeError(f"MT_AUTH_MODE must be iap or firebase, not {self.auth_mode!r}")
        if self.auth_mode == "firebase" and self.insecure_fake_iap:
            # The fake verifier would accept `fake:<email>` on a host with no
            # IAP in front of it.
            raise RuntimeError("MT_INSECURE_FAKE_IAP cannot be used with MT_AUTH_MODE=firebase")
