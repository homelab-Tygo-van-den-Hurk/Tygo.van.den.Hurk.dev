import { Projects, Base16, Education, Career, Competencies } from '#src/config';
import { NodeCompiler } from '@myriaddreamin/typst-ts-node-compiler';
import content from '#src/documents/curriculum-vitae.typ?raw';
import portrait from '#repo/public/head-shot.jpg?inline';
import type { APIRoute } from 'astro';

// Old Standard TT
import OldStandardTtBold from '#repo/public/fonts/old-standard-tt/bold.ttf?inline';
import OldStandardTtRegular from '#repo/public/fonts/old-standard-tt/regular.ttf?inline';
import OldStandardTtItalic from '#repo/public/fonts/old-standard-tt/italic.ttf?inline';

// Source Serif Pro
import SourceSerifProBlackItalics from '#repo/public/fonts/source-serif-pro/black-italics.otf?inline';
import SourceSerifProBlack from '#repo/public/fonts/source-serif-pro/black.otf?inline';
import SourceSerifProBoldItalics from '#repo/public/fonts/source-serif-pro/bold-italics.otf?inline';
import SourceSerifProBold from '#repo/public/fonts/source-serif-pro/bold.otf?inline';
import SourceSerifProExtraLightItalics from '#repo/public/fonts/source-serif-pro/extra-light-italics.otf?inline';
import SourceSerifProExtraLight from '#repo/public/fonts/source-serif-pro/extra-light.otf?inline';
import SourceSerifProItalics from '#repo/public/fonts/source-serif-pro/italics.otf?inline';
import SourceSerifProLightItalics from '#repo/public/fonts/source-serif-pro/light-italics.otf?inline';
import SourceSerifProLight from '#repo/public/fonts/source-serif-pro/light.otf?inline';
import SourceSerifProRegular from '#repo/public/fonts/source-serif-pro/regular.otf?inline';
import SourceSerifProSemiBoldItalics from '#repo/public/fonts/source-serif-pro/semi-bold-italics.otf?inline';
import SourceSerifProSemiBold from '#repo/public/fonts/source-serif-pro/semi-bold.otf?inline';

/** Whether astro should prerender the page. */
export const prerender = true;

const authors = ['Tygo van den Hurk'];
const date = Date.now();
const title = 'Curriculum Vitae Tygo van den Hurk';
const compiler = await NodeCompiler.create({
  fontArgs: [
    {
      fontBlobs: [
        OldStandardTtItalic,
        OldStandardTtBold,
        OldStandardTtRegular,
        SourceSerifProBlackItalics,
        SourceSerifProBlack,
        SourceSerifProBoldItalics,
        SourceSerifProBold,
        SourceSerifProExtraLightItalics,
        SourceSerifProExtraLight,
        SourceSerifProItalics,
        SourceSerifProLightItalics,
        SourceSerifProLight,
        SourceSerifProRegular,
        SourceSerifProSemiBoldItalics,
        SourceSerifProSemiBold,
      ].map(font => {
        const base64 = font.split(",")[1];
        return Buffer.from(base64, "base64");
      }),
    },
  ],
});

const colorSchema = (() => {
  if ("light" in Base16.config) return Base16.config.light;
  else return Base16.config;
})();

const colorsInjection = `#let colors = json(bytes((${
  new TextEncoder().encode(JSON.stringify(colorSchema))
})));\n` as const;

const base64 = portrait.split(",", 2)[1];
const bytes = Uint8Array.from(
  atob(base64),
  c => c.charCodeAt(0),
);

const portraitInjection = `#let portrait(..args) = image(
  bytes((${Array.from(bytes).join(",")})),
  format: "jpg", ..args,
);` as const;

const projectsInjection = `#let projects = json(bytes((${
  new TextEncoder().encode(JSON.stringify(Projects.config))
})));\n` as const;

const educationInjection = `#let education = json(bytes((${
  new TextEncoder().encode(JSON.stringify(Education.config))
})));\n` as const;

const careerInjection = `#let career = json(bytes((${
  new TextEncoder().encode(JSON.stringify(Career.config))
})));\n` as const;

const competenciesInjection = `#let competencies = json(bytes((${
  new TextEncoder().encode(JSON.stringify(Competencies.config))
})));\n` as const;

const mainFileContent = content
  .replace(/#let\s+portrait.*;\n/gui, portraitInjection)
  .replace(/#let\s+competencies\s*=\s*yaml\("[^"]*"\);\s*/gui, competenciesInjection)
  .replace(/#let\s+colors\s*=\s*yaml\("[^"]*"\);\s*/gui, colorsInjection)
  .replace(/#let\s+projects\s*=\s*yaml\("[^"]*"\);\s*/gui, projectsInjection)
  .replace(/#let\s+career\s*=\s*yaml\("[^"]*"\);\s*/gui, careerInjection)
  .replace(/#let\s+education\s*=\s*yaml\("[^"]*"\);\s*/gui, educationInjection);

const document = await compiler.pdf({ 
  mainFileContent,
  authors,
  title,
  date,
});

const buffer = new Uint8Array(document.length);
buffer.set(document);

const headers = { "Content-Type": "application/pdf" } as const;
export const GET: APIRoute = async function GET() {
  return new Response(buffer, { headers });
};
