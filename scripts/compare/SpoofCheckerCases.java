import com.ibm.icu.lang.UCharacter;
import com.ibm.icu.lang.UScript;
import com.ibm.icu.text.Bidi;
import com.ibm.icu.text.SpoofChecker;
import com.ibm.icu.text.UnicodeSet;
import com.ibm.icu.util.VersionInfo;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;

/**
 * Writes pairs of names with the answers of the class SpoofChecker of ICU4J.
 * The test SpoofICUTest reads them. Run it from the root of the repository:
 *
 * java -cp icu4j-79.1.jar scripts/compare/SpoofCheckerCases.java build/cases.txt [pairs] [seed]
 *
 * Each pair is a real name of names.txt and the same name with some characters
 * replaced, taken away or added. A line has these fields, separated by ";":
 * the two names; the skeletons of both for text from left to right; the ones
 * for text from right to left; the kind for each direction; the restriction
 * level of both; the number of systems of digits in both.
 */
public class SpoofCheckerCases {
    static final Path NAMES = Path.of("scripts/compare/names.txt");
    static final Path CONFUSABLES = Path.of("data/18.0.0/security/confusables.txt");

    static final int[] IGNORABLE = {0x200B, 0x200C, 0x200D, 0x2060, 0xAD, 0x200E, 0x200F, 0xFE0F, 0x34F, 0x3164};
    static final int[] MARKS = {0x301, 0x307, 0x308, 0x323, 0x327, 0x338, 0x5B4, 0x64E, 0x93C, 0x3099};
    static final int[] ZEROS = {0x30, 0x660, 0x6F0, 0x966, 0x9E6, 0xE50, 0xFF10, 0x1D7CE};
    static final int[] RIGHT_TO_LEFT = {0x5D0, 0x5D5, 0x5E1, 0x5E9, 0x627, 0x628, 0x647, 0x6CC, 0x7CA, 0x10800};
    static final int[] SIGNS = {'(', ')', '[', ']', '<', '>', '{', '}', '-', '_', ':', '.', ' ', 0xAB, 0xBB};
    static final int[] OVERRIDES = {0x202A, 0x202B, 0x202C, 0x202D, 0x202E, 0x2066, 0x2067, 0x2068, 0x2069};

    static final UnicodeSet PROFILE = new UnicodeSet(SpoofChecker.INCLUSION).addAll(SpoofChecker.RECOMMENDED).freeze();

    static Random random;
    static Map<Integer, List<int[]>> lookAlikes = new HashMap<>();
    static int[] allowed;

    public static void main(String[] args) throws IOException {
        int pairs = args.length > 1 ? Integer.parseInt(args[1]) : 100_000;
        random = new Random(args.length > 2 ? Long.parseLong(args[2]) : 39);
        List<String> names = new ArrayList<>();
        for (String line : Files.readAllLines(NAMES)) {
            if (!line.isEmpty() && !line.startsWith("#")) {
                names.add(line);
            }
        }
        // The last names are the words of other languages. They come as often as the others.
        int words = names.size() - firstWord(names);
        readLookAlikes();
        allowed = new int[PROFILE.size()];
        for (int i = 0; i < allowed.length; i++) {
            allowed[i] = PROFILE.charAt(i);
        }
        SpoofChecker kinds = new SpoofChecker.Builder().setChecks(SpoofChecker.CONFUSABLE).build();
        SpoofChecker levels = new SpoofChecker.Builder()
            .setChecks(SpoofChecker.RESTRICTION_LEVEL | SpoofChecker.MIXED_NUMBERS)
            .setAllowedChars(PROFILE).setRestrictionLevel(SpoofChecker.RestrictionLevel.ASCII).build();
        Path file = Path.of(args[0]);
        if (file.getParent() != null) {
            Files.createDirectories(file.getParent());
        }
        try (PrintWriter out = new PrintWriter(Files.newBufferedWriter(file, StandardCharsets.US_ASCII))) {
            out.printf("# ICU4J %s, Unicode %s, %d pairs%n", VersionInfo.ICU_VERSION, UCharacter.getUnicodeVersion(), pairs);
            for (int i = 0; i < pairs; i++) {
                int at = random.nextBoolean() ? random.nextInt(names.size()) : names.size() - 1 - random.nextInt(words);
                String name = names.get(at);
                String changed = change(name);
                List<String> fields = new ArrayList<>();
                fields.add(hex(name));
                fields.add(hex(changed));
                for (int direction : new int[] {Bidi.LTR, Bidi.RTL}) {
                    fields.add(hex(kinds.getBidiSkeleton(direction, name)));
                    fields.add(hex(kinds.getBidiSkeleton(direction, changed)));
                }
                fields.add(kind(kinds.areConfusable(Bidi.LTR, name, changed)));
                fields.add(kind(kinds.areConfusable(Bidi.RTL, name, changed)));
                SpoofChecker.CheckResult first = new SpoofChecker.CheckResult();
                SpoofChecker.CheckResult second = new SpoofChecker.CheckResult();
                levels.failsChecks(name, first);
                levels.failsChecks(changed, second);
                fields.add(level(first));
                fields.add(level(second));
                fields.add(String.valueOf(first.numerics.size()));
                fields.add(String.valueOf(second.numerics.size()));
                out.println(String.join(";", fields));
            }
        }
    }

    static int firstWord(List<String> names) {
        for (int i = 0; i < names.size(); i++) {
            if (names.get(i).codePoints().anyMatch(each -> each > 0x7F)) {
                return i;
            }
        }
        throw new IllegalStateException("names.txt has no words of other languages");
    }

    /** Collects for each single character the strings with the same prototype. */
    static void readLookAlikes() throws IOException {
        Map<String, List<int[]>> groups = new HashMap<>();
        try (BufferedReader reader = Files.newBufferedReader(CONFUSABLES)) {
            for (String line; (line = reader.readLine()) != null; ) {
                line = line.replace("\uFEFF", "").replaceAll("#.*", "").strip();
                if (line.isEmpty()) {
                    continue;
                }
                String[] fields = line.split(";");
                String prototype = fields[1].strip();
                groups.computeIfAbsent(prototype, key -> new ArrayList<>(List.of(points(key)))).add(points(fields[0].strip()));
            }
        }
        for (List<int[]> group : groups.values()) {
            for (int[] each : group) {
                if (each.length == 1) {
                    lookAlikes.put(each[0], group);
                }
            }
        }
    }

    static int[] points(String field) {
        return Arrays.stream(field.split(" ")).mapToInt(each -> Integer.parseInt(each, 16)).toArray();
    }

    static String change(String name) {
        List<Integer> points = new ArrayList<>(name.codePoints().boxed().toList());
        int changes = 1 + random.nextInt(3);
        // Three pairs of four have look-alikes only, so that many pairs are confusable.
        switch (random.nextInt(4)) {
            case 0 -> replaceAllFromOneScript(points);
            case 1 -> {
                for (int i = 0; i < changes; i++) {
                    changeAnyhow(points, random.nextInt(points.size()));
                }
            }
            default -> {
                boolean isAllowed = random.nextBoolean();
                for (int i = 0; i < changes; i++) {
                    replaceWithLookAlike(points, random.nextInt(points.size()), isAllowed);
                }
            }
        }
        StringBuilder result = new StringBuilder();
        points.forEach(result::appendCodePoint);
        return result.toString();
    }

    /** Replaces one character. The place moves to the next character that has a look-alike. */
    static void replaceWithLookAlike(List<Integer> points, int at, boolean isAllowed) {
        for (int i = 0; i < points.size(); i++) {
            int place = (at + i) % points.size();
            int point = points.get(place);
            List<int[]> group = lookAlikes.getOrDefault(point, List.of()).stream()
                .filter(each -> !(each.length == 1 && each[0] == point))
                .filter(each -> !isAllowed || Arrays.stream(each).allMatch(PROFILE::contains)).toList();
            if (!group.isEmpty()) {
                points.remove(place);
                int[] other = group.get(random.nextInt(group.size()));
                for (int j = other.length - 1; j >= 0; j--) {
                    points.add(place, other[j]);
                }
                return;
            }
        }
    }

    /** Replaces each character that has a look-alike in the script of a first one, chosen at random. */
    static void replaceAllFromOneScript(List<Integer> points) {
        List<int[]> choices = new ArrayList<>();
        points.forEach(point -> lookAlikes.getOrDefault(point, List.of()).stream()
            .filter(each -> each.length == 1 && PROFILE.contains(each[0])
                && UScript.getScript(each[0]) != UScript.getScript(point)).forEach(choices::add));
        if (choices.isEmpty()) {
            replaceWithLookAlike(points, random.nextInt(points.size()), true);
            return;
        }
        int script = UScript.getScript(choices.get(random.nextInt(choices.size()))[0]);
        points.replaceAll(point -> lookAlikes.getOrDefault(point, List.of()).stream()
            .filter(each -> each.length == 1 && PROFILE.contains(each[0]) && UScript.getScript(each[0]) == script)
            .findFirst().map(each -> each[0]).orElse(point));
    }

    static void changeAnyhow(List<Integer> points, int at) {
        switch (random.nextInt(9)) {
            case 0 -> points.set(at, allowed[random.nextInt(allowed.length)]);
            case 1 -> points.set(at, anyCharacter());
            case 2 -> points.add(at, one(IGNORABLE));
            case 3 -> points.add(at + 1, one(MARKS));
            case 4 -> points.add(at, one(ZEROS) + random.nextInt(10));
            case 5 -> points.add(at, one(RIGHT_TO_LEFT));
            case 6 -> points.add(at, one(SIGNS));
            case 7 -> points.add(at, one(OVERRIDES));
            default -> {
                if (points.size() > 1) {
                    points.remove(at);
                }
            }
        }
    }

    static int one(int[] choices) {
        return choices[random.nextInt(choices.length)];
    }

    static int anyCharacter() {
        while (true) {
            int point = random.nextInt(0x20000);
            if (UCharacter.isDefined(point) && !(point >= 0xD800 && point <= 0xDFFF)) {
                return point;
            }
        }
    }

    static String hex(String string) {
        StringBuilder result = new StringBuilder();
        string.codePoints().forEach(each -> result.append(result.isEmpty() ? "" : " ").append(String.format("%04X", each)));
        return result.toString();
    }

    static String kind(int flags) {
        if (flags == 0) {
            return "";
        }
        if ((flags & SpoofChecker.SINGLE_SCRIPT_CONFUSABLE) != 0) {
            return "singleScript";
        }
        return (flags & SpoofChecker.WHOLE_SCRIPT_CONFUSABLE) != 0 ? "wholeScript" : "mixedScript";
    }

    static String level(SpoofChecker.CheckResult result) {
        return switch (result.restrictionLevel) {
            case ASCII -> "asciiOnly";
            case SINGLE_SCRIPT_RESTRICTIVE -> "singleScript";
            case HIGHLY_RESTRICTIVE -> "highlyRestrictive";
            case MODERATELY_RESTRICTIVE -> "moderatelyRestrictive";
            case MINIMALLY_RESTRICTIVE -> "minimallyRestrictive";
            case UNRESTRICTIVE -> "unrestricted";
        };
    }
}
