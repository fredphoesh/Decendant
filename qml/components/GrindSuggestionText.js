.pragma library

// The sentence naming the shot a grind suggestion rests on
// (DialingBlocks::grindSuggestionFor). `when` is the shot's local date and time;
// `translate` is TranslationManager.translate, named so the string scan finds the calls.
function sourceLine(s, targetTitle, when, translate) {
    var profile = String(s.startProfileName || "")
    var setting = String(s.startShotSetting || "")
    var rating = Number(s.startRating || 0)
    switch (String(s.source || "")) {
    case "you":
        return translate("nextGrind.source.you", "Set by you. It stays until you next pull this bean with this profile.")
    case "claude":
        return translate("nextGrind.source.claude", "Suggested by Claude after your last shot.")
    case "match":
        return translate("nextGrind.source.match", "Your %1 shot of %2 at %3 matched your reference shot, so stay there.")
                   .arg(profile).arg(when).arg(setting)
    case "smallDifference":
        return translate("nextGrind.source.small", "Your %1 shot of %2 at %3 was only a little off, so pull it again there.")
                   .arg(profile).arg(when).arg(setting)
    case "firstShot":
        return translate("nextGrind.source.firstShot", "Your %1 shot of %2 at %3 was a little slow, which is common for the first shot of the day.")
                   .arg(profile).arg(when).arg(setting)
    case "earlierBags":
        return earlierBagsText(s, translate)
    case "reference":
        return translate("nextGrind.source.reference", "Your reference shot for %1, %2, at %3.")
                   .arg(profile).arg(when).arg(setting)
    case "tooFine":
        return translate("nextGrind.source.tooFine", "Your %1 shot of %2 at %3 was too fine, so go coarser.")
                   .arg(profile).arg(when).arg(setting)
    case "tooCoarse":
        return translate("nextGrind.source.tooCoarse", "Your %1 shot of %2 at %3 was too coarse, so go finer.")
                   .arg(profile).arg(when).arg(setting)
    case "rated":
        return translate("geniusGrind.source.rated", "Your %1 shot of %2, rated %3, at %4.")
                   .arg(profile).arg(when).arg(rating).arg(setting)
    case "history":
        return translate("geniusGrind.source.history", "Your latest %1 shot of this coffee, %2, at %3.")
                   .arg(profile).arg(when).arg(setting)
    case "sameUgs":
        return translate("geniusGrind.source.sameUgs",
                  "Your %1 shot of %2, rated %3, at %4. It sits at the same UGS as %5.")
                   .arg(profile).arg(when).arg(rating).arg(setting).arg(targetTitle)
    default:
        return rating > 0
            ? translate("geniusGrind.source.derivedRated",
                 "Estimated from your %1 shot of %2, rated %3, at %4, using your grinder calibration.")
                  .arg(profile).arg(when).arg(rating).arg(setting)
            : translate("geniusGrind.source.derived",
                 "Estimated from your %1 shot of %2, at %3, using your grinder calibration.")
                  .arg(profile).arg(when).arg(setting)
    }
}

function earlierBagsText(s, translate) {
    var bags = Number(s.startBags || 0)
    if (s.startSameCoffee)
        return bags > 1
            ? translate("nextGrind.source.sameCoffeeBags", "An estimate for this new bag: where your last %1 bags of this coffee ended up.").arg(bags)
            : translate("nextGrind.source.sameCoffeeBag", "An estimate for this new bag: where your last bag of this coffee ended up.")
    return translate("nextGrind.source.sameRoastBags", "An estimate for this new bag: the middle of your last %1 bags with the same roast level.").arg(bags)
}

// What the app has learned about this grinder and bag, added under the reason; "" when nothing.
function learnedText(s, translate) {
    var out = []
    if (Number(s.stepPairs || 0) > 0)
        out.push(translate("nextGrind.learned.step", "On your grinder, moving %1 changes the time by about %2%, going by %3 pairs of your shots.")
                     .arg(s.step).arg(s.stepPercent).arg(s.stepPairs))
    if (Number(s.ageingDays || 0) > 0)
        out.push(translate("nextGrind.learned.ageing", "These beans are ageing: at the same grind they run %1% faster than %2 days ago.")
                     .arg(s.ageingPercent).arg(s.ageingDays))
    return out.join(" ")
}

// How far the number is from the shot it rests on: "0.5 finer". "about" while the size of
// the move is a rule of thumb, not learned from this grinder's shots.
function moveText(s, translate) {
    var fine = s.source === "tooFine"
    var steps = Number(s.moveSteps || 1)
    var amount = Math.round(steps * Number(s.step || 1) * 100) / 100
    var sure = steps === 1 || Number(s.stepPairs || 0) > 0
    return (fine ? (sure ? translate("nextGrind.note.coarser", "%1 coarser") : translate("nextGrind.note.aboutCoarser", "about %1 coarser"))
                 : (sure ? translate("nextGrind.note.finer", "%1 finer") : translate("nextGrind.note.aboutFiner", "about %1 finer"))).arg(amount)
}

// The Next Grind popup's account of a calculated number: { title, body }. `s` is the
// suggestion as GrindSuggestionRequest.computed.
function basis(s, targetTitle, when, translate) {
    var profile = String(s.startProfileName || "")
    var setting = String(s.startShotSetting || "")
    var sameProfile = profile === targetTitle
    var shot = sameProfile
        ? translate("nextGrind.basis.same", "Same bean and profile, ground at %1.").arg(setting)
        : translate("nextGrind.basis.other", "Same bean on %1, ground at %2.").arg(profile).arg(setting)
    var title = translate("nextGrind.basis.title", "Based on your shot of %1").arg(when)
    var source = String(s.source || "")
    if (source === "earlierBags")
        return { title: translate("nextGrind.basis.estimate", "Estimate"), body: earlierBagsText(s, translate) }
    if (source === "match")
        return { title: title, body: shot + " " + translate("nextGrind.basis.match", "It matched your reference shot, so stay there.") }
    if (source === "smallDifference")
        return { title: title, body: shot + " " + translate("nextGrind.basis.small",
                 "It was only a little off, no more than two shots at one grind often differ. Pull it again before you change anything.") }
    if (source === "firstShot")
        return { title: title, body: shot + " " + translate("nextGrind.basis.firstShot",
                 "It was a little slow, which is common for the first shot of the day. If the next one follows soon, keep this grind.") }
    // Another profile's shot, converted: never worded as a verdict on this one's grind.
    var rough = translate("nextGrind.basis.rough",
        "%1 is a rough estimate from that, as you have no usable shot of this bean on %2 yet.")
        .arg(s.setting).arg(targetTitle)
    if (!sameProfile && (source === "tooFine" || source === "tooCoarse"))
        return { title: title, body: shot + " " + faultText(s, translate) + " " + rough }
    if (source === "tooFine" || source === "tooCoarse")
        return { title: title, body: shot + " " + faultText(s, translate) + " "
            + (source === "tooFine"
               ? translate("nextGrind.basis.coarser", "So go coarser, to %1.")
               : translate("nextGrind.basis.finer", "So go finer, to %1.")).arg(s.setting) }
    if (source === "reference")
        return { title: title, body: shot + " " + translate("nextGrind.basis.reference",
                 "It is your reference shot for this profile.") }
    if (source === "rated" || source === "sameUgs")
        return { title: title, body: shot + " " + translate("nextGrind.basis.rated",
                 "You rated it %1, your best with this bean.").arg(s.startRating) }
    if (source === "history")
        return { title: title, body: shot + " " + translate("nextGrind.basis.history",
                 "It is your cleanest recent shot, so keep that grind.") }
    return { title: title, body: shot + " " + rough }
}

// Why the shot was judged too fine or too coarse (ShotAnalysis grindCallBasis).
function faultText(s, translate) {
    var fine = s.source === "tooFine"
    switch (String(s.startBasis || "")) {
    case "pressureRescue":
        return translate("nextGrind.fault.rescue",
            "It was too fine: the pressure was raised by hand at %1 s to keep it flowing.").arg(s.startRescueSec)
    case "choked":
        return translate("nextGrind.fault.choked", "It was much too fine: the puck choked.")
    case "overshoot":
        return translate("nextGrind.fault.overshoot", "It was much too coarse: it gushed past its target.")
    case "reference":
        return fine ? translate("nextGrind.fault.slower", "It was too fine: it ran slower than your reference shot.")
                    : translate("nextGrind.fault.faster", "It was too coarse: it ran faster than your reference shot.")
    case "yield":
        return fine ? translate("nextGrind.fault.cut", "It was too fine: it ran slowly and was stopped before its target.")
                    : translate("nextGrind.fault.extended", "It was too coarse: it was run on past its target.")
    default:
        return fine ? translate("nextGrind.fault.below", "It was too fine: the flow stayed below the profile's target.")
                    : translate("nextGrind.fault.above", "It was too coarse: the flow ran above the profile's target.")
    }
}
