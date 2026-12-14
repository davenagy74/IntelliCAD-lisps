# IntelliCAD-lisps

`tlen.lsp` adds **TLEN**, a command that sums the lengths or numeric dimension measurements of selected drawing entities.

## Load and run

1. Save `tlen.lsp` locally. In the CAD application's command line, run `APPLOAD` and select the file. If your host uses a different loader, enter `(load "path/to/tlen.lsp")` at its AutoLISP prompt.
2. Enter `TLEN`, select the objects and press Enter.
3. Read the selected-object count and total in the command line and the alert dialog. The total is formatted in decimal mode with a precision argument of three. Display settings can suppress trailing zeros.

The selection filter accepts:

| Entity | What TLEN adds |
| --- | --- |
| `LINE`, `LWPOLYLINE`, `POLYLINE` | Curve length from the start to the end parameter, including curved polyline segments where the host exposes them through its curve API. |
| `ARC`, `ELLIPSE`, `SPLINE` | Length along the selected curve, not the chord between its endpoints. |
| `DIMENSION` | Absolute numeric value of the ActiveX `Measurement` property, or DXF group 42 when the property is unavailable. A missing or non-numeric value is skipped. |

Standalone circles, block references and entities outside this filter are excluded. The displayed count is the size of the selection. It can include a dimension whose value was skipped. TLEN does not change the selected drawing entities.

## Dimension limits

TLEN adds raw measurements and does not distinguish dimension subtypes. Use comparable linear dimensions when you need a total length. A radial or diametric dimension contributes its radius or diameter, respectively. Angular measurements do not represent lengths. An ordinate dimension, when exposed as a number, represents a value along an axis relative to an origin. Only combine dimensions when their measurement meanings match the intended calculation. TLEN does not use manually overridden dimension text or convert units, and selecting a curve and its dimension can count the same quantity twice.

## Clipboard and compatibility

The command attempts to copy **only the formatted numeric total** as plain text using Windows COM's `htmlfile` clipboard interface. It replaces the existing clipboard text on success. A compatible CAD host needs Visual LISP/ActiveX support for `vl-load-com`, the `vlax-*` curve and object calls, and dimension access. The clipboard additionally depends on `htmlfile` and clipboard permissions. The routine does not trap COM errors or verify the return value of the clipboard write, so an unavailable or blocked call can interrupt the command before the summary is shown. Support varies by CAD product, release and entity subtype.

## Example

Draw two separate lines, 30 and 45 drawing units long. Run `TLEN` and select only those lines. The expected count is **2** and the total is **75** drawing units (for example, `75.000`). If the clipboard write succeeds, paste to retrieve the numeric text.
