/*
 * render.ts
 *
 * Copyright (C) 2020-2022 Posit Software, PBC
 */

import { kOutputExt, kOutputFile, kServer } from "../config/constants.ts";
import { Format, Metadata } from "../config/types.ts";
import { kJupyterEngine, kKnitrEngine } from "../execute/types.ts";
import { dirAndStem } from "./path.ts";

export function inputFilesDir(input: string) {
  const [_, stem] = dirAndStem(input);
  return stem + "_files";
}

// rmarkdown derived figures dir
// (https://github.com/rstudio/rmarkdown/blob/e561d8b1a2693a0975c3443f2e2d6cee475298a3/R/render.R#L633-L639)
export function figuresDir(pandocTo?: string) {
  if (pandocTo === "html4") {
    pandocTo = "html";
  }
  pandocTo = (pandocTo || "html").replace(/[\+\-].*$/, "");
  return "figure-" + pandocTo;
}

export function isServerShiny(format?: Format) {
  const server = format?.metadata[kServer] as Metadata | undefined;
  return server?.["type"] === "shiny";
}

export function isServerShinyPython(
  format: Format,
  engine: string | undefined,
) {
  return isServerShiny(format) && engine === kJupyterEngine;
}

export function isServerShinyKnitr(
  format: Format,
  engine: string | undefined,
) {
  return isServerShiny(format) && engine === kKnitrEngine;
}

export function formatOutputFile(format: Format) {
  let outputFile = format.pandoc[kOutputFile];
  if (outputFile) {
    if (format.render[kOutputExt]) {
      // use endsWith to handle compound extensions (e.g. "onepage.html")
      const expectedSuffix = `.${format.render[kOutputExt]}`;
      if (!outputFile.endsWith(expectedSuffix)) {
        outputFile = `${outputFile}${expectedSuffix}`;
      }
    }
  }
  return outputFile;
}
