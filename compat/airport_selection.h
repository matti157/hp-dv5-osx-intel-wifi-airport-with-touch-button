/* Snow Leopard / HP dv5 adaptation by matti157, 2026-12-12.
 * Original authors and licenses are retained below. */
#pragma once

// With an empty ESS list, AUTO_JOIN blocks selection until OS X names a network.
static inline void sl_forget_selection(struct ieee80211com *ic)
{
    ic->ic_flags |= IEEE80211_F_AUTO_JOIN;
    ic->ic_flags &= ~IEEE80211_F_DESBSSID;
    memset(ic->ic_des_bssid, 0, sizeof(ic->ic_des_bssid));
    memset(ic->ic_des_essid, 0, sizeof(ic->ic_des_essid));
    ic->ic_des_esslen = 0;
    ieee80211_disable_rsn(ic);
}
