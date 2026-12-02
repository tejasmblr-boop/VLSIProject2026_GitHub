#!/bin/bash
# keep only TEST lines and DRC reason lines
grep -v -E 'Contact size|scmos|Input style|section drc|OK types|Assuming|^$|width x|microns|lambda:|Root cell|Magic|Starting|Using|Processing|Error area'