// Read the widget position at drop time: tray contents and floating margins can change.
const query = `(function(){
    for(const p of panels()){
        if(p.location!=="bottom") continue;
        const w=p.widgets().find(a=>a.type==="io.github.staradian.dotshift");
        if(!w) continue;
        const g=w.geometry, s=screenGeometry(p.screen);
        print(JSON.stringify([s.x,s.y,s.width,s.height,g.x,g.y,g.width,g.height,p.height]));
        return;
    }
})()`;
function target(raw, pos, n) {
    if (!raw) return -1;
    const [x,y,width,height,left,top,w,h,thickness] = JSON.parse(raw);
    if (w !== n*24+8 || h<=0) return -1;
    for(const panel of workspace.windowList()){
        if(!panel.dock || panel.minimized) continue;
        const r=panel.frameGeometry;
        if(r.x<x-1 || r.x+r.width>x+width+1 || Math.abs(r.y+r.height-y-height)>1 || r.width<left+w) continue;
        const center=r.y+top+h/2;
        if(pos.y<Math.max(r.y,center-thickness/2) || pos.y>=Math.min(r.y+r.height,center+thickness/2)) continue;
        const i=Math.floor((pos.x-r.x-left-4)/24);
        if(i>=0 && i<n) return i;
    }
    return -1;
}
// KWin can clamp the frame while the pointer continues across the panel.
const poll=new QTimer();
poll.interval=25;
let drag=null;
function pointer(){return workspace.cursorPos}
let shown=-2;
function highlight(i){
    if(i===shown)return;
    shown=i;
    const code=`for(const p of panels()){
        const w=p.widgets().find(a=>a.type==="io.github.staradian.dotshift");
        if(!w)continue;
        w.currentConfigGroup=["General"];
        w.writeConfig("dragDot",${i});
        w.reloadConfig();
    }`;
    callDBus("org.kde.plasmashell","/PlasmaShell","org.kde.PlasmaShell","evaluateScript",code);
}
highlight(-1);
function send(d,i){
    const w=d.win, dest=workspace.desktops[i];
    if(!dest || dest===d.from || workspace.currentDesktop!==d.from ||
       !workspace.windowList().includes(w) || w.resize || w.fullScreen || drag) return;
    w.desktops=[dest];
    if(!w.maximizeMode && !w.tile){
        const g=w.frameGeometry;
        w.frameGeometry={x:d.x,y:d.y,width:g.width,height:g.height};
    }
}
function sample(d,finished){
    if(d.win.resize || d.win.fullScreen) return;
    const p=pointer(), pos={x:p.x,y:p.y};
    const near=workspace.windowList().some(w=>w.dock && pos.y>=w.frameGeometry.y && pos.y<w.frameGeometry.y+w.frameGeometry.height);
    if(!near){highlight(-1); d.raw=null; return}
    if(!d.raw){
        if(d.pending && !finished)return;
        d.pending=true;
        callDBus("org.kde.plasmashell","/PlasmaShell","org.kde.PlasmaShell","evaluateScript",query,raw=>{
            d.pending=false;
            if(!raw || (drag && drag!==d))return;
            if(finished)send(d,target(raw,pos,workspace.desktops.length));
            else if(drag===d)d.raw=raw;
        });
        return;
    }
    const i=target(d.raw,pos,workspace.desktops.length);
    if(finished)send(d,i);
    else highlight(i>=0 && workspace.desktops[i]!==d.from ? i : -1);
}
poll.timeout.connect(()=>{
    if(drag && drag.win.move)sample(drag,false);
});
function watch(w){
    function begin(){
        if(!w.move || w.resize || w.fullScreen || (!w.normalWindow && !w.dialog) || drag?.win===w)return;
        const g=w.frameGeometry;
        drag={win:w,x:g.x,y:g.y,from:workspace.currentDesktop};
        poll.start();
    }
    w.interactiveMoveResizeStarted.connect(begin);
    w.moveResizedChanged.connect(begin);
    w.interactiveMoveResizeStepped.connect(begin);
    w.interactiveMoveResizeFinished.connect(()=>{
        if(drag?.win!==w)return;
        const d=drag;
        drag=null;
        poll.stop();
        highlight(-1);
        sample(d,true);
    });
}
workspace.windowRemoved.connect(w=>{if(drag?.win===w){poll.stop();highlight(-1);drag=null}});
workspace.windowAdded.connect(watch);
workspace.windowList().forEach(watch);
