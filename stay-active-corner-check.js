ObjC.import('AppKit');
var p = $.NSEvent.mouseLocation, s = $.NSScreen.screens, near = 0, M = 15;
for (var i = 0; i < s.count; i++) {
  var f = s.objectAtIndex(i).frame;
  var nx = Math.abs(p.x - f.origin.x) <= M || Math.abs(p.x - (f.origin.x + f.size.width)) <= M;
  var ny = Math.abs(p.y - f.origin.y) <= M || Math.abs(p.y - (f.origin.y + f.size.height)) <= M;
  var inside = p.x >= f.origin.x - M && p.x <= f.origin.x + f.size.width + M && p.y >= f.origin.y - M && p.y <= f.origin.y + f.size.height + M;
  if (inside && nx && ny) near = 1;
}
near + " " + Math.round(p.x) + "," + Math.round(p.y) + " screens=" + s.count;
