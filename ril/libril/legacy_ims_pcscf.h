// Proposal only: I9305 vendor-v6 bridge. No modem/property writes.
#pragma once
#include <arpa/inet.h>
#include <array>
#include <cstdint>
#include <map>
#include <mutex>
#include <string>
#include <vector>
namespace legacy_ims_pcscf {
constexpr int kMaxCid = 8; // observed rmnet_usb0..7; unsupported CIDs fail closed
struct Property { bool present=false; uint32_t serial=0; std::string value; };
using Properties = std::array<Property, 6>;
using Snapshot = std::array<Properties, kMaxCid>;
struct Call {
    int cid=0; int active=0; int status=0;
    std::string interfaceName, type, addresses;
};
inline bool sameBearer(const Call& a, const Call& b) {
    return a.cid==b.cid && a.interfaceName==b.interfaceName && a.type==b.type
            && a.addresses==b.addresses;
}
inline bool eligible(const Call& c) {
    return c.cid>0 && c.cid<=kMaxCid && c.status==0 && (c.active==1 || c.active==2)
            && c.interfaceName=="rmnet_usb"+std::to_string(c.cid-1)
            && !c.addresses.empty();
}
inline std::string freshAddresses(const Properties& before, const Properties& now) {
    std::string result;
    std::vector<std::array<unsigned char,16>> seen4, seen6;
    for (size_t i=0;i<now.size();++i) {
        if (!now[i].present || (before[i].present && before[i].serial==now[i].serial)
                || (now[i].serial & 1)) return {}; // absent, stale or dirty
        const int family=i<3 ? AF_INET : AF_INET6;
        std::array<unsigned char,16> address{};
        if (inet_pton(family,now[i].value.c_str(),address.data())!=1) return {};
        bool zero=true; for (unsigned char byte:address) zero &= byte==0;
        if (zero) continue;
        auto& seen=family==AF_INET ? seen4 : seen6;
        bool duplicate=false; for (const auto& previous:seen) duplicate |= previous==address;
        if (duplicate) continue;
        seen.push_back(address);
        char canonical[INET6_ADDRSTRLEN];
        if (!inet_ntop(family,address.data(),canonical,sizeof(canonical))) return {};
        if (!result.empty()) result+=' ';
        result+=canonical;
    }
    return result;
}
class State {
    struct Pending { int serial; Snapshot before; bool conflicted=false; };
    struct Cached { Call call; std::string pcscf; };
    std::mutex mutex;
    std::map<int,Pending> pending; // per radio slot; all setups, not only IMS
    std::map<int,std::map<int,Cached>> cache;
public:
    // reader runs under this mutex. Never hold it while invoking vendor/HIDL callbacks.
    template<class Reader> void begin(int slot,int serial,bool ims,Reader read) {
        std::lock_guard<std::mutex> guard(mutex);
        cache.erase(slot); // conservative: a new setup may reuse any CID
        auto old=pending.find(slot);
        if (old!=pending.end()) { old->second.conflicted=true; return; }
        Pending p; p.serial=serial; p.conflicted=!ims;
        if (ims) for (int cid=1;cid<=kMaxCid;++cid) p.before[cid-1]=read(cid);
        pending.emplace(slot,std::move(p));
    }
    template<class Reader> std::string complete(int slot,int serial,bool success,
                                                const Call& call,Reader read) {
        std::lock_guard<std::mutex> guard(mutex);
        auto it=pending.find(slot);
        if (it==pending.end()) return {};
        // A nonmatching response invalidates the slot rather than attributing another setup.
        if (it->second.serial!=serial) { pending.erase(it); cache.erase(slot); return {}; }
        Pending p=std::move(it->second); pending.erase(it);
        if (p.conflicted || !success || !eligible(call)) return {};
        auto addresses=freshAddresses(p.before[call.cid-1],read(call.cid));
        if (!addresses.empty()) cache[slot][call.cid]=Cached{call,addresses};
        return addresses;
    }
    // Call once for the COMPLETE list, before forwarding either solicited or unsolicited list.
    std::vector<std::string> list(int slot,const std::vector<Call>& calls) {
        std::lock_guard<std::mutex> guard(mutex);
        std::vector<std::string> result(calls.size());
        auto slotIt=cache.find(slot); if (slotIt==cache.end()) return result;
        for (auto it=slotIt->second.begin();it!=slotIt->second.end();) {
            size_t found=calls.size(); bool duplicate=false;
            for(size_t i=0;i<calls.size();++i) if(calls[i].cid==it->first) {
                duplicate |= found!=calls.size(); found=i;
            }
            if(found==calls.size() || duplicate || !eligible(calls[found])
                    || !sameBearer(it->second.call,calls[found])) it=slotIt->second.erase(it);
            else {result[found]=it->second.pcscf;++it;}
        }
        return result;
    }
    void invalidate(int slot) {
        std::lock_guard<std::mutex> guard(mutex);pending.erase(slot);cache.erase(slot);
    }
};
} // namespace
