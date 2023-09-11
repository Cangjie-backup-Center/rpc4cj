
from std import collection.*
from protobuf import protobuf.*

public class Person_Teacher <: MessageLite & TypedMessage<Person_Teacher> {
    private var p_name = Pb3String()
    private var p_age = Int32(0)
    private var p_gender = Person_Gender.empty()
    private var p_subject = Person_Subject.empty()

    public init() {
        m_innerInit()
    }

    public mut prop name: String { get() { p_name.get() } set(i_vtmp) { p_name.set(i_vtmp); markDirty() } }

    public mut prop age: Int32 { get() { p_age } set(i_vtmp) { p_age = i_vtmp; markDirty() } }

    public mut prop gender: Person_Gender { get() { p_gender } set(i_vtmp) { p_gender = i_vtmp; markDirty() } }

    public mut prop subject: Person_Subject { get() { p_subject } set(i_vtmp) { p_subject = i_vtmp; markDirty() } }

    protected func m_size(): Int64 {
        var i_tmp = 0
        if (!p_name.isEmpty()) { i_tmp += 1 + binSize(p_name.data) }
        if (p_age != 0) { i_tmp += 1 + varintSize(p_age) }
        if (!p_gender.isEmpty()) { i_tmp += 1 + varintSize(p_gender.value()) }
        if (!p_subject.isEmpty()) { i_tmp += 1 + varintSize(p_subject.value()) }
        return i_tmp
    }

    protected func m_isEmpty(): Bool {
        p_name.isEmpty() && p_age == 0 && p_gender.isEmpty() && p_subject.isEmpty()
    }

    protected func m_clear(): Unit {
        p_name.clear()
        p_age = 0
        p_gender = Person_Gender.empty()
        p_subject = Person_Subject.empty()
    }

    public func copyFrom(src: Person_Teacher): Person_Teacher {
        p_name = src.p_name
        p_age = src.p_age
        p_gender = src.p_gender
        p_subject = src.p_subject
        m_innerCopyFrom(src)
        return this
    }

    public func clone(): Person_Teacher {
        return Person_Teacher().copyFrom(this)
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => p_name.unpack(src)
                case 2 => p_age = src.parseInt32()
                case 3 => p_gender = Person_Gender.parse(src.parseInt32())
                case 4 => p_subject = Person_Subject.parse(src.parseInt32())
                case _ => m_unknown(src, i_tmp)
            }
        }
        markDirty()
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!p_name.isEmpty()) { out.append(10); out.packBin(p_name.data) }
        if (p_age != 0) { out.append(16); out.packVarint(p_age) }
        if (!p_gender.isEmpty()) { out.append(24); out.packVarint(p_gender.value()) }
        if (!p_subject.isEmpty()) { out.append(32); out.packVarint(p_subject.value()) }
        m_unknown(out)
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!p_name.isEmpty()) { i_tmp.append("name", p_name.get()) }
        if (p_age != 0) { i_tmp.append("age", p_age) }
        if (!p_gender.isEmpty()) { i_tmp.append("gender", p_gender) }
        if (!p_subject.isEmpty()) { i_tmp.append("subject", p_subject) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { Person_Teacher() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = Person_Teacher(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = Person_Teacher(); i_tmp.unpack(src); i_tmp }

    protected func m_hashCode(): Int64 {
        var _x = DefaultHasher()
        return _x.finish()
    }
    public operator func !=(src: Person_Teacher): Bool { !(this == src) }
    public operator func ==(src: Person_Teacher): Bool {
        name == src.name
    }
}

public class Person_Student_TestRecord <: MessageLite & TypedMessage<Person_Student_TestRecord> {
    private var p_subject = Person_Subject.empty()
    private var p_score = Int32(0)

    public init() {
        m_innerInit()
    }

    public mut prop subject: Person_Subject { get() { p_subject } set(i_vtmp) { p_subject = i_vtmp; markDirty() } }

    public mut prop score: Int32 { get() { p_score } set(i_vtmp) { p_score = i_vtmp; markDirty() } }

    protected func m_size(): Int64 {
        var i_tmp = 0
        if (!p_subject.isEmpty()) { i_tmp += 1 + varintSize(p_subject.value()) }
        if (p_score != 0) { i_tmp += 1 + varintSize(p_score) }
        return i_tmp
    }

    protected func m_isEmpty(): Bool {
        p_subject.isEmpty() && p_score == 0
    }

    protected func m_clear(): Unit {
        p_subject = Person_Subject.empty()
        p_score = 0
    }

    public func copyFrom(src: Person_Student_TestRecord): Person_Student_TestRecord {
        p_subject = src.p_subject
        p_score = src.p_score
        m_innerCopyFrom(src)
        return this
    }

    public func clone(): Person_Student_TestRecord {
        return Person_Student_TestRecord().copyFrom(this)
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => p_subject = Person_Subject.parse(src.parseInt32())
                case 2 => p_score = src.parseInt32()
                case _ => m_unknown(src, i_tmp)
            }
        }
        markDirty()
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!p_subject.isEmpty()) { out.append(8); out.packVarint(p_subject.value()) }
        if (p_score != 0) { out.append(16); out.packVarint(p_score) }
        m_unknown(out)
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!p_subject.isEmpty()) { i_tmp.append("subject", p_subject) }
        if (p_score != 0) { i_tmp.append("score", p_score) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { Person_Student_TestRecord() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = Person_Student_TestRecord(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = Person_Student_TestRecord(); i_tmp.unpack(src); i_tmp }

    protected func m_hashCode(): Int64 {
        var _x = DefaultHasher()
        return _x.finish()
    }
    public operator func !=(src: Person_Student_TestRecord): Bool { !(this == src) }
    public operator func ==(src: Person_Student_TestRecord): Bool {
        score == src.score
    }
}

public class Person_Student <: MessageLite & TypedMessage<Person_Student> {
    private var p_name = Pb3String()
    private var p_age = Int32(0)
    private var p_gender = Person_Gender.empty()
    public let records = RepeatedMessage<Person_Student_TestRecord>()

    public init() {
        m_init(records)
        m_innerInit()
    }

    public mut prop name: String { get() { p_name.get() } set(i_vtmp) { p_name.set(i_vtmp); markDirty() } }

    public mut prop age: Int32 { get() { p_age } set(i_vtmp) { p_age = i_vtmp; markDirty() } }

    public mut prop gender: Person_Gender { get() { p_gender } set(i_vtmp) { p_gender = i_vtmp; markDirty() } }

    protected func m_size(): Int64 {
        var i_tmp = 0
        if (!p_name.isEmpty()) { i_tmp += 1 + binSize(p_name.data) }
        if (p_age != 0) { i_tmp += 1 + varintSize(p_age) }
        if (!p_gender.isEmpty()) { i_tmp += 1 + varintSize(p_gender.value()) }
        if (!records.isEmpty()) { for (i_itmp in records) { i_tmp += 1 + binSize(i_itmp) } }
        return i_tmp
    }

    protected func m_isEmpty(): Bool {
        p_name.isEmpty() && p_age == 0 && p_gender.isEmpty() && records.isEmpty()
    }

    protected func m_clear(): Unit {
        p_name.clear()
        p_age = 0
        p_gender = Person_Gender.empty()
        records.clear()
    }

    public func copyFrom(src: Person_Student): Person_Student {
        p_name = src.p_name
        p_age = src.p_age
        p_gender = src.p_gender
        records.copyFrom(src.records)
        m_innerCopyFrom(src)
        return this
    }

    public func clone(): Person_Student {
        return Person_Student().copyFrom(this)
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => p_name.unpack(src)
                case 2 => p_age = src.parseInt32()
                case 3 => p_gender = Person_Gender.parse(src.parseInt32())
                case 4 => s_add(records, src)
                case _ => m_unknown(src, i_tmp)
            }
        }
        markDirty()
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!p_name.isEmpty()) { out.append(10); out.packBin(p_name.data) }
        if (p_age != 0) { out.append(16); out.packVarint(p_age) }
        if (!p_gender.isEmpty()) { out.append(24); out.packVarint(p_gender.value()) }
        if (!records.isEmpty()) { for (i_itmp in records) { out.append(34); out.packVarint(i_itmp.size); i_itmp.pack(out) } }
        m_unknown(out)
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!p_name.isEmpty()) { i_tmp.append("name", p_name.get()) }
        if (p_age != 0) { i_tmp.append("age", p_age) }
        if (!p_gender.isEmpty()) { i_tmp.append("gender", p_gender) }
        if (!records.isEmpty()) { i_tmp.append("records", records) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { Person_Student() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = Person_Student(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = Person_Student(); i_tmp.unpack(src); i_tmp }

    protected func m_hashCode(): Int64 {
        var _x = DefaultHasher()
        return _x.finish()
    }
    public operator func !=(src: Person_Student): Bool { !(this == src) }
    public operator func ==(src: Person_Student): Bool {
        name == src.name
    }
}

public enum Person_Gender <: Enum<Person_Gender> {
    MAN | FEMALE

    public func value(): Int32 {
        match(this) {
            case MAN => 0
            case FEMALE => 1
        }
    }

    public func toString(): String {
        match(this) {
            case MAN => "MAN"
            case FEMALE => "FEMALE"
        }
    }

    public operator func==(value: Person_Gender) {
        match((this, value)) {
            case (MAN, MAN) => true
            case (FEMALE, FEMALE) => true
            case _ => false
        }
    }

    public func isEmpty() { match (this) { case MAN => true case _ => false } }

    public static func empty(): Person_Gender { MAN }

    public static func parse(value: Int32): Person_Gender {
        match(value) {
            case 0 => MAN
            case 1 => FEMALE
            case _ => throw InvalidEnumValueException("Person_Gender", value)
        }
    }

    public static func parse(value: String): Person_Gender {
        match(value) {
            case "MAN" => MAN
            case "FEMALE" => FEMALE
            case _ => throw UnmatchedEnumStringException("Person_Gender", value)
        }
    }
}

public enum Person_Subject <: Enum<Person_Subject> {
    LANGUAGE | MATH | HISTORY

    public func value(): Int32 {
        match(this) {
            case LANGUAGE => 0
            case MATH => 1
            case HISTORY => 2
        }
    }

    public func toString(): String {
        match(this) {
            case LANGUAGE => "LANGUAGE"
            case MATH => "MATH"
            case HISTORY => "HISTORY"
        }
    }

    public operator func==(value: Person_Subject) {
        match((this, value)) {
            case (LANGUAGE, LANGUAGE) => true
            case (MATH, MATH) => true
            case (HISTORY, HISTORY) => true
            case _ => false
        }
    }

    public func isEmpty() { match (this) { case LANGUAGE => true case _ => false } }

    public static func empty(): Person_Subject { LANGUAGE }

    public static func parse(value: Int32): Person_Subject {
        match(value) {
            case 0 => LANGUAGE
            case 1 => MATH
            case 2 => HISTORY
            case _ => throw InvalidEnumValueException("Person_Subject", value)
        }
    }

    public static func parse(value: String): Person_Subject {
        match(value) {
            case "LANGUAGE" => LANGUAGE
            case "MATH" => MATH
            case "HISTORY" => HISTORY
            case _ => throw UnmatchedEnumStringException("Person_Subject", value)
        }
    }
}

public class Person <: MessageLite & TypedMessage<Person> {
    protected init() { m_innerInit() }
    protected func m_size(): Int64 { 0 }
    protected func m_isEmpty(): Bool { true }
    protected func m_clear(): Unit { }
    public func copyFrom(src: Person): Person { m_innerCopyFrom(src); return this }
    public func clone(): Person { return Person().copyFrom(this) }
    public func unpack<T>(src: T): Unit where T <: BytesReader { while (!src.isEmpty()) { m_unknown(src, src.parseTag()) }; markDirty() }
    public func pack<T>(out: T): Unit where T <: BytesWriter { m_unknown(out) }
    public func toString(): String { "{}" }
    public func packi(out: BytesWriter) { pack(out) }
    public func unpacki(src: BytesReader) { unpack(src) }

    public static func empty() { Person() }
    public static func fromBytes(src: Collection<Byte>) { let m = Person(); m.unpack(src); m }
    public static func fromBytes(src: BytesReader) { let m = Person(); m.unpack(src); m }
    protected func m_hashCode(): Int64 {
        var _x = DefaultHasher()
        return _x.finish()
    }
    public operator func !=(src: Person): Bool { !(this == src) }
    public operator func ==(src: Person): Bool {
        this.m_hashCode() == src.m_hashCode()
    }
}

public class School <: MessageLite & TypedMessage<School> {
    public let className = MapField<Int32, String>(0)
    public let teacherArray = RepeatedMessage<Person_Teacher>()
    public let studentArray = RepeatedMessage<Person_Student>()
    private var p_testOneof = School_Oneof_TestOneof.None

    public init() {
        m_init(className)
        m_init(teacherArray)
        m_init(studentArray)
        m_innerInit()
    }

    public mut prop testOneof: School_Oneof_TestOneof { get() { p_testOneof } set(i_vtmp) { m_assign(p_testOneof, i_vtmp); p_testOneof = i_vtmp; markDirty() } }

    public prop hasId: Bool { get() { match(p_testOneof) { case Id(_) => true case _ => false } } }
    public mut prop id: String { get() { match (p_testOneof) { case Id(i_vtmp) => i_vtmp case _ => throw UnexpectedOneofException() } } set(i_vtmp) { m_assign(p_testOneof); p_testOneof = School_Oneof_TestOneof.Id(i_vtmp); markDirty() } }

    public prop hasNumber: Bool { get() { match(p_testOneof) { case Number(_) => true case _ => false } } }
    public mut prop number: String { get() { match (p_testOneof) { case Number(i_vtmp) => i_vtmp case _ => throw UnexpectedOneofException() } } set(i_vtmp) { m_assign(p_testOneof); p_testOneof = School_Oneof_TestOneof.Number(i_vtmp); markDirty() } }

    public prop hasNikename: Bool { get() { match(p_testOneof) { case Nikename(_) => true case _ => false } } }
    public mut prop nikename: String { get() { match (p_testOneof) { case Nikename(i_vtmp) => i_vtmp case _ => throw UnexpectedOneofException() } } set(i_vtmp) { m_assign(p_testOneof); p_testOneof = School_Oneof_TestOneof.Nikename(i_vtmp); markDirty() } }

    protected func m_size(): Int64 {
        var i_tmp = 0
        if (!className.isEmpty()) { for ((i_ktmp, i_vtmp) in className) { var i_stmp = 0; if (i_ktmp != 0) { i_stmp += 1 + varintSize(i_ktmp) }; if (!i_vtmp.isEmpty()) { i_stmp += 1 + binSize(i_vtmp) }; i_tmp += 1 + varintSize(i_stmp) + i_stmp } }
        if (!teacherArray.isEmpty()) { for (i_itmp in teacherArray) { i_tmp += 1 + binSize(i_itmp) } }
        if (!studentArray.isEmpty()) { for (i_itmp in studentArray) { i_tmp += 1 + binSize(i_itmp) } }
        match (p_testOneof) {
            case Id(i_vtmp) => i_tmp += 1 + binSize(i_vtmp)
            case Number(i_vtmp) => i_tmp += 1 + binSize(i_vtmp)
            case Nikename(i_vtmp) => i_tmp += 1 + binSize(i_vtmp)
            case _ => ()
        }
        return i_tmp
    }

    protected func m_isEmpty(): Bool {
        className.isEmpty() && teacherArray.isEmpty() && studentArray.isEmpty() && p_testOneof.isEmpty()
    }

    protected func m_clear(): Unit {
        className.clear()
        teacherArray.clear()
        studentArray.clear()
        m_assign(p_testOneof); p_testOneof = None
    }

    public func copyFrom(src: School): School {
        className.copyFrom(src.className)
        teacherArray.copyFrom(src.teacherArray)
        studentArray.copyFrom(src.studentArray)
        m_assign(p_testOneof); p_testOneof = m_init(src.p_testOneof.clone())
        m_innerCopyFrom(src)
        return this
    }

    public func clone(): School {
        return School().copyFrom(this)
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => let i_stmp = subReader(src); var i_ktmp = Int32(0); var i_vtmp = ""; while (!i_stmp.isEmpty()) { match (i_stmp.parseTag()[0]) { case 1 => i_ktmp = i_stmp.parseInt32() case 2 => i_vtmp = i_stmp.parseString() case _ => throw ParseValueExecption("map") } }; s_add(className, i_ktmp, i_vtmp)
                case 2 => s_add(teacherArray, src)
                case 3 => s_add(studentArray, src)
                case 5 => testOneof = School_Oneof_TestOneof.Id(src.parseString())
                case 6 => testOneof = School_Oneof_TestOneof.Number(src.parseString())
                case 7 => testOneof = School_Oneof_TestOneof.Nikename(src.parseString())
                case _ => m_unknown(src, i_tmp)
            }
        }
        markDirty()
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!className.isEmpty()) { for ((i_ktmp, i_vtmp) in className) { out.append(10); var i_stmp = 0; if (i_ktmp != 0) { i_stmp += 1 + varintSize(i_ktmp) }; if (!i_vtmp.isEmpty()) { i_stmp += 1 + binSize(i_vtmp) }; out.packVarint(i_stmp); if (i_ktmp != 0) { out.append(8); out.packVarint(i_ktmp) }; if (!i_vtmp.isEmpty()) { out.append(18); out.packBin(i_vtmp) } } }
        if (!teacherArray.isEmpty()) { for (i_itmp in teacherArray) { out.append(18); out.packVarint(i_itmp.size); i_itmp.pack(out) } }
        if (!studentArray.isEmpty()) { for (i_itmp in studentArray) { out.append(26); out.packVarint(i_itmp.size); i_itmp.pack(out) } }
        match (p_testOneof) {
            case Id(i_vtmp) => out.append(42); out.packBin(i_vtmp)
            case Number(i_vtmp) => out.append(50); out.packBin(i_vtmp)
            case Nikename(i_vtmp) => out.append(58); out.packBin(i_vtmp)
            case _ => ()
        }
        m_unknown(out)
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!className.isEmpty()) { i_tmp.append("className", className) }
        if (!teacherArray.isEmpty()) { i_tmp.append("teacherArray", teacherArray) }
        if (!studentArray.isEmpty()) { i_tmp.append("studentArray", studentArray) }
        match (p_testOneof) {
            case Id(i_vtmp) => i_tmp.append("id", i_vtmp)
            case Number(i_vtmp) => i_tmp.append("number", i_vtmp)
            case Nikename(i_vtmp) => i_tmp.append("nikename", i_vtmp)
            case _ => ()
        }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { School() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = School(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = School(); i_tmp.unpack(src); i_tmp }

    protected func m_hashCode(): Int64 {
        var _x = DefaultHasher()
        return _x.finish()
    }
    public operator func !=(src: School): Bool { !(this == src) }
    public operator func ==(src: School): Bool {
        this.m_hashCode() == src.m_hashCode()
    }
}

public enum School_Oneof_TestOneof <: OneofGroup {
    Id(String) | Number(String) | Nikename(String) | None

    public func clone(): School_Oneof_TestOneof {
        match (this) {
            case _ => this
        }
    }

    public func mutableData(): ?MessageLite {
        match (this) {
            case _ => Option<MessageLite>.None
        }
    }

    public func isEmpty(): Bool {
        match (this) {
            case None => true
            case _ => false
        }
    }

    public func toString() {
        match (this) {
            case Id(v) => "Id(${v})"
            case Number(v) => "Number(${v})"
            case Nikename(v) => "Nikename(${v})"
            case None => "None"
        }
    }

    public func which() {
        match (this) {
            case Id(_) => "id"
            case Number(_) => "number"
            case Nikename(_) => "nikename"
            case None => ""
        }
    }

    public func hashCode(): Int64 {
        var _x = DefaultHasher()
        return _x.finish()
    }
}
