## tabs ui/behavior: high

- [x] feature: minimum floating sidebar width
- [x] feature: hover trigger window increase 
- [x] bug: animation glitch
  - Tab components now hide before collapse and appear after expansion, but the transition still looks abrupt.
  - On expansion, components appear a split second after the sidebar finishes opening.
  - On collapse, components disappear immediately, leaving an empty sidebar while it slides closed.
  -  [ ] Acceptable for now; later, synchronize component visibility with the sidebar motion for a smoother transition.
  - [ ] also the nav bar closes before the web contenet (will do later)
- [x] bug: full screen vertical sidebar blank space at tope and wrong toggle button postion
    - [ ] very very minor color differece on the rounded broders of web content + nav bar and the sidebar
- [x] bug: full screen hover floating sidebar blank space above sidebar
    - [x] size control: keep the floating panel below the navigation row with a small gap, as in the updated sketch; do not cover the toolbar.
- [x] bug/glitch: reside handler or sizebar resize handle is offsted to left when in stnd window ie have to hold click slightly left of the viewable seperation to increase decrease width of sidebar
- [x] feature: add slight ui to show where resize handle is
- [x] bug/glitch: mac os traffic light positioning doesn't align horizontally with the toggle button
    - [ ] all good just these a little more left padding in side bar closed, std window
- [ ] change/patch: detach the cmd + shift + a option ie tab search if necessary. we will be adding a completely new thing for this later. you are free to supress this feature so that this doesn't cross with sidebar for now. we have removed the button for now but pressing cmd + shift + a still tirggers the tab search

- [x] in full screen mac os window title bar is still sticky to location bar view (the component containing nav buttons, omnibox and stuff) - should be independed ie when window title bar (the one containing mac os traffic lights button that shows when you hover at the top) should come down independently and not be sticky to the nav bar, but could be location bar view thing so can be ignore for now
    - [ ] fixed but the window title bar is fully tranparent, which is good lokwy but can be confuing in state where sidebar collased - looks odd

- [ ] feature/change: remove the opaque tab highlighting when on tab and add a subtle transpare tile over the active tab
- [ ] feature/change: 
- [ ] feature/change: add gerome logo instead of chrome on new tabs
- [ ] feature/add: drag to pin
- [ ] feature: gutter in web content horizontal tabs mode in std window (no gutter in full screen mode while horizontal tabs too)

### ideas (for later) - don't do this without asking

- [ ] switch sidebar to right side