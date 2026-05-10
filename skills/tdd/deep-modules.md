# Deep modules

From "A Philosophy of Software Design" (Ousterhout):

**Deep module** = small interface + lots of implementation

```
┌─────────────────────┐
│   Small interface   │  ← Few methods, simple params
├─────────────────────┤
│                     │
│  Deep implementation│  ← Complex logic hidden
│                     │
└─────────────────────┘
```

**Shallow module** = large interface + little implementation (avoid)

```
┌─────────────────────────────────┐
│       Large interface           │  ← Many methods, complex params
├─────────────────────────────────┤
│  Thin implementation            │  ← Just passes through
└─────────────────────────────────┘
```

When designing interfaces, ask:

- Can I reduce the number of methods?
- Can I simplify the parameters?
- Can I hide more complexity inside?
