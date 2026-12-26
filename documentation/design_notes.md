# Washing Machine Controller (SystemVerilog)

## Design Notes

The mode is latched when the cycle starts.

When the door opens, the state and timer hold and process outputs go low.

Known limits: no drain after rinse, no door input debounce.
