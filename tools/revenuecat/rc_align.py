#!/usr/bin/env python3
"""Inspect or align RevenueCat for mealplangrocerylist.
Modes: inspect | apply. RC_PROJECT_ID may be empty: the project is then
discovered by name (contains 'mealplan'); revenuecat_discover.yml prints it.
Apply: push store credentials from CI secrets (flags only printed), create
missing products both platforms (pro_weekly/monthly/yearly/yrdisc
subscriptions, pro_lifetime/pro_lifetime_discount non-consumable), attach
all to entitlement pro, ensure offering default packages carry both
platform products. Never submits anything."""
import json,os,sys,urllib.error,urllib.request
API="https://api.revenuecat.com/v2"
PROJECT=os.environ.get("RC_PROJECT_ID","").strip()
BUNDLE=os.environ.get("BUNDLE_ID","com.roidnet.mealplan.grocerylist")
PACKAGE=os.environ.get("PACKAGE_NAME","com.roidnet.mealplan.grocerylist")
MODE=sys.argv[1] if len(sys.argv)>1 else "inspect"
SUFFIXES=["pro_weekly","pro_monthly","pro_yearly","pro_yrdisc","pro_lifetime","pro_lifetime_discount"]
TYPES={"pro_weekly":"subscription","pro_monthly":"subscription","pro_yearly":"subscription","pro_yrdisc":"subscription","pro_lifetime":"non_consumable","pro_lifetime_discount":"non_consumable"}
PACKAGES={"pro_weekly":"$rc_weekly","pro_monthly":"$rc_monthly","pro_yearly":"$rc_yearly","pro_yrdisc":"yearly_discount","pro_lifetime":"$rc_lifetime","pro_lifetime_discount":"lifetime_discount"}
FAILURES=[]
def call(method,path,body=None):
    url=path if path.startswith("http") else API+path
    data=json.dumps(body).encode() if body is not None else None
    req=urllib.request.Request(url,data=data,method=method,headers={"Authorization":"Bearer "+os.environ["REVENUECAT_DEV_KEY"],"Content-Type":"application/json","Accept":"application/json"})
    try:
        with urllib.request.urlopen(req,timeout=60) as resp:
            raw=resp.read().decode("utf-8","replace")
            return resp.status,(json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        raw=e.read().decode("utf-8","replace")
        try: parsed=json.loads(raw)
        except Exception: parsed={"raw":raw[:500]}
        return e.code,parsed
def list_all(path):
    items,url=[],path+("&" if "?" in path else "?")+"limit=100"
    while url:
        status,data=call("GET",url)
        if status>=300:
            print("GET",url,"->",status,json.dumps(data)[:500]); FAILURES.append(f"GET {path} {status}"); break
        items+=data.get("items",[])
        nxt=data.get("next_page"); url=("https://api.revenuecat.com"+nxt) if nxt else None
    return items
def discover_project():
    """Resolve RC_PROJECT_ID when unset: the one project whose name
    contains 'mealplan' (spaces/punctuation ignored). Prints only matches."""
    global PROJECT
    if PROJECT:
        return PROJECT
    items, url = [], "/projects?limit=100"
    while url:
        status, data = call("GET", url)
        if status >= 300:
            print("GET /projects ->", status, json.dumps(data)[:400]); return ""
        items += data.get("items", [])
        nxt = data.get("next_page")
        url = ("https://api.revenuecat.com" + nxt) if nxt else None
    def norm(s): return "".join(ch for ch in (s or "").lower() if ch.isalnum())
    matches = [p for p in items if "mealplan" in norm(p.get("name"))]
    for p in matches:
        print("RC_PROJECT_MATCH", p.get("id"), p.get("name"))
    if len(matches) != 1:
        print("RESULT rc_project_discovery matches=", len(matches),
              "- pass project_id input / RC_PROJECT_ID explicitly")
        return ""
    PROJECT = matches[0]["id"]
    return PROJECT

def flag_summary(app):
    out={}
    for section in ("app_store","play_store"):
        sub=app.get(section) or {}
        for k,v in sub.items():
            if k.endswith("_configured"): out[f"{section}.{k}"]=v
            if "vendor" in k: out[f"{section}.{k}_present"]=bool(v)
    return out
def state():
    apps=list_all(f"/projects/{PROJECT}/apps")
    products=list_all(f"/projects/{PROJECT}/products")
    entitlements=list_all(f"/projects/{PROJECT}/entitlements")
    offerings=list_all(f"/projects/{PROJECT}/offerings")
    app_type={a["id"]:a.get("type") for a in apps}
    prod_by_id={p["id"]:p for p in products}
    print("APPS")
    for a in apps:
        ident=((a.get("app_store") or {}).get("bundle_id") or (a.get("play_store") or {}).get("package_name") or "")
        print(" ",a["id"],a.get("type"),a.get("name"),ident,json.dumps(flag_summary(a)))
    print("PRODUCTS",len(products))
    for p in sorted(products,key=lambda x:(str(app_type.get(x.get("app_id"))),x.get("store_identifier",""))):
        print(" ",app_type.get(p.get("app_id")),p.get("store_identifier"),p.get("type"),p.get("state"),p["id"])
    print("ENTITLEMENTS")
    for e in entitlements:
        attached=list_all(f"/projects/{PROJECT}/entitlements/{e['id']}/products")
        ids=[x.get("id") or x.get("product_id") for x in attached]
        print(" ",e.get("lookup_key"),e["id"],"products:",sorted(f"{app_type.get(prod_by_id[i].get('app_id'))}:{prod_by_id[i].get('store_identifier')}" for i in ids if i in prod_by_id))
    print("OFFERINGS")
    offering_packages={}
    for o in offerings:
        pkgs=list_all(f"/projects/{PROJECT}/offerings/{o['id']}/packages")
        offering_packages[o.get("lookup_key")]=(o,pkgs)
        print(" ",o.get("lookup_key"),o["id"],"current=",o.get("is_current"))
        for pkg in pkgs:
            attached=list_all(f"/projects/{PROJECT}/packages/{pkg['id']}/products")
            desc=[]
            for x in attached:
                pid=(x.get("product_id") or x.get("id") or (x.get("product") or {}).get("id"))
                p=prod_by_id.get(pid,{})
                desc.append(f"{app_type.get(p.get('app_id'))}:{p.get('store_identifier')}[{x.get('eligibility_criteria')}]")
            print("    pkg",pkg.get("lookup_key"),pkg["id"],sorted(desc))
    return apps,products,entitlements,offerings,offering_packages
def normalize_pem(value):
    v=(value or "").strip().strip('"').strip("'").replace("\\n","\n").strip()
    if "BEGIN" not in v:
        body="".join(v.split()); lines=[body[i:i+64] for i in range(0,len(body),64)]
        v="-----BEGIN PRIVATE KEY-----\n"+"\n".join(lines)+"\n-----END PRIVATE KEY-----"
    return v+"\n"
def write(label,method,path,body=None):
    status,data=call(method,path,body)
    print(label,"->",status)
    if status>=300:
        print("  ERROR",json.dumps(data)[:600]); FAILURES.append(f"{label} {status}")
    return status,data
def suffix_of(store_id):
    for suf in SUFFIXES:
        if store_id==suf or store_id.endswith("."+suf) or store_id.startswith(suf+":") or ("."+suf+":") in store_id:
            return suf
    return None
def apply(apps,products,entitlements,offering_packages):
    ios=next((a for a in apps if a.get("type")=="app_store" and (a.get("app_store") or {}).get("bundle_id")==BUNDLE),None)
    play=next((a for a in apps if a.get("type")=="play_store" and (a.get("play_store") or {}).get("package_name")==PACKAGE),None)
    print("ios_app",ios and ios["id"],"play_app",play and play["id"])
    if not ios: FAILURES.append("ios app missing"); return
    present={k:bool(os.environ.get(k)) for k in ("ASC_KEY_P8","ASC_KEY_ID","ASC_ISSUER_ID","ASC_SUBSCRIPTION_KEY_P8","ASC_SUBSCRIPTION_KEY_ID","ASC_SUBSCRIPTION_ISSUER_ID","GOOGLE_PLAY_SERVICE_ACCOUNT_JSON","ASC_VENDOR_NUMBER","REVENUECAT_DEV_KEY")}
    print("secret presence (names only):",json.dumps(present))
    flags=flag_summary(ios)
    app_store={"bundle_id":BUNDLE}
    if present["ASC_KEY_P8"]:
        app_store["app_store_connect_api_key"]=normalize_pem(os.environ["ASC_KEY_P8"])
        app_store["app_store_connect_api_key_id"]=os.environ["ASC_KEY_ID"]
        app_store["app_store_connect_api_key_issuer"]=os.environ["ASC_ISSUER_ID"]
    if present["ASC_SUBSCRIPTION_KEY_P8"]:
        app_store["subscription_private_key"]=normalize_pem(os.environ["ASC_SUBSCRIPTION_KEY_P8"])
        app_store["subscription_key_id"]=os.environ["ASC_SUBSCRIPTION_KEY_ID"]
        app_store["subscription_key_issuer"]=os.environ["ASC_SUBSCRIPTION_ISSUER_ID"]
    app_store["app_store_connect_vendor_number"]=os.environ.get("ASC_VENDOR_NUMBER") or "91129713"
    write("update iOS app credentials","POST",f"/projects/{PROJECT}/apps/{ios['id']}",{"app_store":app_store})
    if play:
        pflags=flag_summary(play)
        if any(v for k,v in pflags.items() if "service_account" in k):
            print("Play service account already configured; not rewriting")
        elif present["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"]:
            write("update Play app service account","POST",f"/projects/{PROJECT}/apps/{play['id']}",{"play_store":{"package_name":PACKAGE,"play_service_account_credentials_json":os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"]}})
        else:
            print("Play SA missing and no JSON secret present"); FAILURES.append("play sa missing")
    else:
        print("Play app missing in RC project"); FAILURES.append("play app missing")
    # Products both platforms. Apple ids are <bundle>.pro_*; Play ids are
    # plain pro_* (Play rejects the 5-segment prefixed id for this dotted
    # package), RC store_identifier for a Play subscription is
    # <productId>:<basePlanId>. A wrong-format Play product is deleted and
    # recreated with the exact store id.
    # Legacy single-lifetime product from the pre-Plus design: it blocks
    # the $rc_lifetime package, so remove it from RevenueCat.
    for p in list(products):
        if p.get("store_identifier")=="meal_pack_lifetime":
            print("deleting legacy RC product",p["id"])
            write(f"delete legacy {p['id']}","DELETE",f"/projects/{PROJECT}/products/{p['id']}")
            products.remove(p)
    by_key={(p.get("app_id"),p.get("store_identifier")):p for p in products}
    wanted={}  # (app_id, suffix) -> rc product id
    for suf in SUFFIXES:
        play_id=(suf if TYPES[suf]=="non_consumable"
                 else f"{suf}:{suf[4:]}")
        for app,store_id in ((ios,f"{BUNDLE}.{suf}"),(play,play_id)):
            if not app: continue
            existing=None
            for p in products:
                if p.get("app_id")==app["id"] and suffix_of(p.get("store_identifier",""))==suf:
                    existing=p; break
            if existing and existing.get("store_identifier")!=store_id:
                print("product wrong format, deleting",app.get("type"),existing.get("store_identifier"))
                write(f"delete product {existing['id']}","DELETE",f"/projects/{PROJECT}/products/{existing['id']}")
                existing=None
            if existing:
                wanted[(app["id"],suf)]=existing["id"]
                print("product exists",app.get("type"),existing.get("store_identifier"),existing["id"])
            else:
                status,data=write(f"create product {app.get('type')} {store_id}","POST",f"/projects/{PROJECT}/products",{"store_identifier":store_id,"app_id":app["id"],"type":TYPES[suf],"display_name":suf})
                if status<300 and data.get("id"): wanted[(app["id"],suf)]=data["id"]
    pro=next((e for e in entitlements if e.get("lookup_key")=="pro"),None)
    if not pro:
        status,data=write("create entitlement pro","POST",f"/projects/{PROJECT}/entitlements",{"lookup_key":"pro","display_name":"Pro"})
        pro=data if status<300 else None
    if pro and wanted:
        write("attach products to entitlement pro","POST",f"/projects/{PROJECT}/entitlements/{pro['id']}/actions/attach_products",{"product_ids":sorted(set(wanted.values()))})
    default=offering_packages.get("default")
    if not default:
        status,data=write("create offering default","POST",f"/projects/{PROJECT}/offerings",{"lookup_key":"default","display_name":"Default","is_current":True})
        if status<300: default=(data,[])
    if default:
        offering,pkgs=default
        by_lookup={p.get("lookup_key"):p for p in pkgs}
        for suf,lookup in PACKAGES.items():
            pkg=by_lookup.get(lookup)
            if not pkg:
                # Reuse a package whose attached products match this suffix.
                status,data=write(f"create package {lookup}","POST",f"/projects/{PROJECT}/offerings/{offering['id']}/packages",{"lookup_key":lookup,"display_name":suf})
                if status<300: pkg=data
            if not pkg: continue
            ids=[wanted[(a["id"],suf)] for a in (ios,play) if a and (a["id"],suf) in wanted]
            if ids:
                write(f"attach {suf} to pkg {lookup}","POST",f"/projects/{PROJECT}/packages/{pkg['id']}/actions/attach_products",{"products":[{"product_id":i,"eligibility_criteria":"all"} for i in ids]})
def main():
    if not os.environ.get("REVENUECAT_DEV_KEY"):
        print("REVENUECAT_DEV_KEY secret is empty/missing (org secret not reaching repo?)"); return 1
    if not discover_project():
        return 1
    print(f"mode={MODE} project={PROJECT}")
    print("== BEFORE ==")
    apps,products,entitlements,offerings,offering_packages=state()
    if MODE=="apply":
        print("== APPLY =="); apply(apps,products,entitlements,offering_packages)
        print("== AFTER =="); state()
    if FAILURES:
        print("FAILURES:",FAILURES); return 1
    print("OK"); return 0
if __name__=="__main__": sys.exit(main())
