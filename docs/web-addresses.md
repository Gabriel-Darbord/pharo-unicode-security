# Web addresses

[pharo-whatwg-url](https://github.com/Gabriel-Darbord/pharo-whatwg-url) reads an
address as a browser does, and gives the name of the host in both forms: the one
with `xn--`, and the one that a person reads. It does not tell when this name
looks like another one. This library does.

This library does not load pharo-whatwg-url, and needs nothing of it. To use both:

```smalltalk
Metacello new
	baseline: 'WhatwgUrl';
	repository: 'github://Gabriel-Darbord/pharo-whatwg-url:main/src';
	load
```

## Does it look like a host that I know?

```smalltalk
| known host |
known := SpoofNameGroups new.
known addAll: #( 'paypal.com' 'example.org' ).
host := (WhatwgUrl fromString: 'https://xn--pypal-4ve.com/login') parsedHost.
host serialized. "'xn--pypal-4ve.com'"
known lookAlikesOf: host unicode. "#('paypal.com')"
```

Give `unicode`, and not `serialized`: in the form with `xn--`, nothing looks alike.
The name that the address really has is no look-alike of itself:

```smalltalk
| known |
known := SpoofNameGroups new.
known add: 'paypal.com'.
known lookAlikesOf: (WhatwgUrl fromString: 'https://PayPal.com/') parsedHost unicode. "#()"
```

## Can I show it to a person?

A mail or a page can show the form with letters when each label is safe, and the
form with `xn--` when one is not. Browsers do something similar.

```smalltalk
| host isSafe |
host := (WhatwgUrl fromString: 'https://xn--pypal-4ve.com/') parsedHost.
isSafe := ($. split: host unicode) allSatisfy: [ :label | (SpoofName on: label) isSafe ].
(isSafe ifTrue: [ host unicode ] ifFalse: [ host serialized ]). "'xn--pypal-4ve.com'"
```

Look at each label alone. A name such as a Greek word before `.com` uses two
scripts, and is normal.

This is not enough alone. A label that is all in Cyrillic is safe, and can look like a
Latin word:

```smalltalk
| host label |
host := (WhatwgUrl fromString: 'https://xn--e1argc3h.com/') parsedHost.
label := ($. split: host unicode) first.
(SpoofName on: label) isSafe. "true"
(SpoofComparison of: label with: 'scope') isConfusable. "true"
```

So ask both questions: is the label safe, and does the host look like one that
matters to you?

## Limits

- The host is one part of an address. In
  `https://paypal.com.example.org/`, the host is `paypal.com.example.org`, and
  this library sees nothing wrong with it.
- An IP address and an opaque host have no names. Ask `isDomain` first.
- A host with Hebrew or Arabic letters is shown in another order in a text from
  right to left: see [Strings and names](usage.md#hebrew-and-arabic).
