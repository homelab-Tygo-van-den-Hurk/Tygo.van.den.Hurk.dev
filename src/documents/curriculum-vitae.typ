// START OVERWRITE - BELOW WILL BE OVERWRITTEN BY ASTRO

/** This is my main portrait. */
#let portrait(..args) = image("../../public/head-shot.jpg", format: "jpg", ..args);

/** The color's we'll be using to make this CV. */
#let colors = yaml("../../.config/base16.yaml");
#if colors.at("light", default: none) != none { colors = colors.light }

/** The projects I've done that I want to show off. */
#let projects = yaml("../../.config/projects.yaml");

/** My education and the diplomas I've earned at so far.*/
#let education = yaml("../../.config/education.yaml");

/** My career and the places I've worked at so far.*/
#let career = yaml("../../.config/career.yaml");

/** My competencies, skills and the tools I've learned to use.*/
#let competencies = yaml("../../.config/competencies.yaml");

// END OVERWRITE - ABOVE WILL BE OVERWRITTEN BY ASTRO

#show heading.where(level: 1): set text(font: "Old Standard TT");
#show heading.where(level: 2): set text(font: "Old Standard TT");

#set page(paper: "a4", margin: 0em);
#set page(fill: rgb(colors.base00));
#set text(fill: rgb(colors.base04));
#set text(font: "Source Serif Pro");
#set text(weight: "regular");

/** Creates a level 2 header. */
#let h2(..args) = text(
  fill: rgb(colors.base05),
  heading(level: 2, ..args),
);

/** Creates a line. */
#let line(
  color: rgb(colors.base05),
  height: .08em,
  width: 100%,
  ..args,
) = box(
  stroke: height + color,
  width: width,
  height: 0em,
);

/** Maps a number to a month string. Used for entries*/
#let month_map = (
  none, // In Typst months in dates start at 1 not 0.
  "Jan", "Feb", "Mar", "Apr", "May", "Jun",
  "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
);

/** An entry is a job I worked at, or an education I followed. */
#let entry(instance, first: false, last: false) = box(
  width: 100%,
  {
    if not first {box(width: 100%, height: 0.1em)}
    grid(
      columns: (1em, 1fr),
      {
        stack(
          box(
            inset: (top: 0.12em),
            circle(
              radius: 0.2em,
              stroke: rgb(colors.base05),
              fill: rgb(colors.base07),
            ),
          ),
          if not last {
            box(
              inset: (left:0.2em),
              place(
                top + center,
                box(
                  width: 0em,
                  height: 11em,
                  stroke: rgb(colors.base05),
                )
              )
            )
          },
        )
      },
      {
        text(
          fill: rgb(colors.base05),
          heading(level: 3, instance.name),
        );
        upper(instance.description);
        linebreak();
        text(instance.location);
        linebreak();

        let toDate(input) = if type(input) == datetime { 
          return input
        } else if input == none {
          return datetime.today();
        } else if type(input) == str {
          let date = input.split("T").at(0);
          let segments = date.split("-");
          return datetime(
            year: int(segments.at(0)), 
            month: int(segments.at(1)),
            day: int(segments.at(2)),
          );
        };

        let start_date = toDate(instance.at("start_date", default: none));
        let end_date = toDate(instance.at("end_date", default: none));

        let s_y = start_date.year();
        let e_y = end_date.year();
        let s_m = month_map.at(start_date.month());
        let e_m = month_map.at(end_date.month());

        let day_matches = end_date.day() == datetime.today().day();
        let month_matches = end_date.month() == datetime.today().month();
        let year_matches = end_date.year() == datetime.today().year();

        if day_matches and month_matches and year_matches {
          [#s_m #s_y - Present]
        } else {
          [#s_m #s_y - #e_m #e_y]
        }
      },
    );
  },
)

/** Converts a project to content */
#let project(instance) = box(width: 100%, inset: 0.5em, {
  align(center, 
    text(
      fill: rgb(colors.base05),
      weight: "bold",
      heading(level: 3, {
        metadata(instance.repo);
        if lower(instance.user) != "tygo-van-den-hurk" { 
          text(fill: rgb(colors.base0D), link(
            "https://github.com/" + instance.user,
            if lower(instance.user) == "tygo-van-den-hurk" {
              "Personal"
            } else if lower(instance.user) == "homelab-tygo-van-den-hurk" {
              "HomeLab"
            } else if lower(instance.user) == "school-tygo-van-den-hurk" {
              "School"
            } else if lower(instance.user) == "legacy-tygo-van-den-hurk" {
              "Legacy"
            } else {
              instance.user
            }
          ));
          [ \/ ];
        }
        text( fill: rgb(colors.base0D), link(
          "https://github.com/" + instance.user + "/" + instance.repo,
          instance.repo
        ));
      },
    ),
  ));
  par(justify: true, instance.desc);
});

/** The left side of the PDF */
#let aside = box(
  fill: rgb(colors.base01),
  height: 100%,
  width: 18em,
  inset: (x: 1em, top: 2.25em),
  {
    align(center, box(
      clip: true,
      radius: 2.5cm,
      width: 5cm,
      height: 5cm,
      move(
        dy: 0em,
        portrait(
          width: 100%,
          height: 6cm,
          fit: "cover",
        ),
      ),
    ));

    text(
      fill: rgb(colors.base05),
      size: 13pt,
      align(center, 
        heading(
          level: 1,
          [Tygo van den Hurk]
        ),
      ),
    );
    line();
    upper(align(center, strong[Software Engineer]));

    box(width: 100%, height: 1em);
    align(center, h2[General Information]);
    line();
    grid(
      columns: (auto, auto),
      column-gutter: 0.3em,
      row-gutter: 0.7em,
      align(right, upper[*Location*: ]),
      align(left, [Eindhoven, NL /*, the Netherlands*/]),
      align(right, upper[*Site*: ]),
      align(left, text(fill: rgb(colors.base0D), link(
        "https://tygo.van.den.hurk.dev/",
        "tygo.van.den.hurk.dev",
      ))),
      align(right, upper[*Linkedin*: ]),
      align(left, text(fill: rgb(colors.base0D), link(
        "https://redirects.tygo.van.den.hurk.dev/linkedin",
        "Tygo van den Hurk",
      ))),
      align(right, upper[*GitHub*: ]),
      align(left, text(fill: rgb(colors.base0D), link(
        "https://redirects.tygo.van.den.hurk.dev/github/personal",
        "Tygo-van-den-Hurk",
      ))),
    );
    
    box(width: 100%, height: 1em);
    align(center, h2[Tools]);
    line();
    par(
      justify: true, 
      competencies.tools.join([*,* ], last: [*,* and ]),
    );

    box(width: 100%, height: 1em);
    align(center, h2[Programming Languages]);
    line();
    par(
      justify: true, 
      competencies.languages.join([*,* ], last: [*,* and ]),
    );

    box(width: 100%, height: 1em);
    align(center, h2[Skills]);
    line();
    par(
      justify: true, 
      competencies.skills.join([*,* ], last: [*,* and ]),
    );
  },
);

/** The main content of the PDF */
#let main = box(inset: 1em, columns(2,
  gutter: 1em, 
  {
    align(center, h2[Education]);
    line();
    grid(
      columns: (1fr,),
      ..education.filter(instance => instance
        .at("show_on", default:(:))
        .at("pdf", default: true)
      ).enumerate().map(((index, instance)) =>
        entry(instance, 
          last: index == education.len() - 1,
          first: index == 0,
        ),
      ),
    );

    box(width: 100%, height: .25em);
    align(center, h2[Projects]);
    line();
    projects.fold([], (prev, instance) => prev + project(instance));
    
    box(width: 100%, height: .25em);
    colbreak(weak: true);
    align(center, h2[Experience]);
    line();
    grid(
      columns: (1fr,),
      ..career.filter(instance => instance
        .at("show_on", default:(:))
        .at("pdf", default: true)
      ).enumerate().map(((index, instance)) =>
        entry(instance, 
          last: index == education.len() - 1,
          first: index == 0,
        ),
      ),
    );

    box(width: 100%, height: .25em);
    align(center, h2[Notice]);
    line();
    {
      set par(justify:  true);
      let today = datetime.today();
      let year = today.year();
      let month = month_map.at(today.month());
      let day = if (1, 21, 31).contains(today.day()) {
        [#today.day()#super("s" + "t")]
      } else if (2, 22).contains(today.day()) {
        [#today.day()#super("n" + "d")]
      } else if (3, 23).contains(today.day()) {
        [#today.day()#super("r" + "d")]
      } else {
        [#today.day()#super("t" + "h")]
      };
      [
        This document was compiled on the #day of #month. #year. an up to date
        document is compiled weekly. For an updated version visit #text(
          fill: rgb(colors.base0D), link(
          "https://tygo.van.den.hurk.dev/curriculum-vitae.pdf",
          "my website",
        ));.
      ]
    }
  },
));

#grid(
  columns: (18em, 1fr),
  gutter: (0em, 1em),
  aside,
  main,
);

// Renders the next page in the base16 colors for inspection.
#if false {
  pagebreak(weak: false);
  let rectangle(..args) = box(..args, width: 100%, height: 25%);
  let txt = {
    {
      set text(font: "Old Standard TT");
      linebreak();
      strong[Old Standard TT];
      linebreak();
      [Old Standard TT];
      linebreak();
      emph[Old Standard TT];
      linebreak();
      strong(emph[Old Standard TT]);
    };
    linebreak();
    {
      set text(font: "Source Serif Pro");
      linebreak();
      strong[Source Serif Pro];
      linebreak();
      [Source Serif Pro];
      linebreak();
      emph[Source Serif Pro];
      linebreak();
      strong(emph[Source Serif Pro]);
    };
    linebreak();
    {
      set text(font: "Libertinus Serif");
      linebreak();
      strong[Libertinus Serif];
      linebreak();
      [Libertinus Serif];
      linebreak();
      emph[Libertinus Serif];
      linebreak();
      strong(emph[Libertinus Serif]);
    };
  };

  grid(
    columns: 4, rows: 4,
    rectangle(fill: rgb(colors.base00), txt),
    rectangle(fill: rgb(colors.base01), txt),
    rectangle(fill: rgb(colors.base02), txt),
    rectangle(fill: rgb(colors.base03), txt),
    rectangle(fill: rgb(colors.base04), txt),
    rectangle(fill: rgb(colors.base05), txt),
    rectangle(fill: rgb(colors.base06), txt),
    rectangle(fill: rgb(colors.base07), txt),
    rectangle(fill: rgb(colors.base08), txt),
    rectangle(fill: rgb(colors.base09), txt),
    rectangle(fill: rgb(colors.base0A), txt),
    rectangle(fill: rgb(colors.base0B), txt),
    rectangle(fill: rgb(colors.base0C), txt),
    rectangle(fill: rgb(colors.base0D), txt),
    rectangle(fill: rgb(colors.base0E), txt),
    rectangle(fill: rgb(colors.base0F), txt),
  )
}
