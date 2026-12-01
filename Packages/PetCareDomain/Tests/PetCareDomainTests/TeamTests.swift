import Foundation
import Testing
@testable import PetCareDomain

@Suite("Care team")
struct TeamTests {
    let pet = PetID()
    let today = LocalDate(year: 2026, month: 11, day: 30)

    func member(_ role: Role, start: Int = 0, end: Int = 0, early: Int = 0,
                grants: Set<Grant> = [.seeHomeDetails]) -> CareTeamMember {
        let terms = role == .petSitter
            ? MembershipTerms.petSitter(AccessWindow(start: today.adding(days: start), end: today.adding(days: end),
                                                     earlyAccessDays: early), grants: grants)
            : MembershipTerms(role: role, grants: grants)
        return CareTeamMember(petID: pet, userID: UserID(), terms: terms)
    }

    // MARK: Terms

    @Test func onlyPetSittersHaveAWindow() {
        var terms = MembershipTerms(role: .coOwner)
        #expect(terms.window == nil)
        #expect(terms.access == .always)

        let window = AccessWindow.starting(today)
        terms.makePetSitter(window)
        #expect(terms.role == .petSitter)
        #expect(terms.access == .window(window))

        terms.setRole(.regularSitter)
        #expect(terms.window == nil, "Leaving the pet sitter role drops the dates")
        terms.setWindow(window)
        #expect(terms.window == nil, "Non-sitters can't be given dates")
    }

    @Test func defaultWindowIsFourDaysWithThreeEarly() {
        let window = AccessWindow.starting(today)
        #expect(window.start == today)
        #expect(window.end == today.adding(days: 3))
        #expect(window.earlyAccessDays == 3)
        #expect(AccessWindow(start: today, end: today.adding(days: -2)).end == today, "End never before start")
    }

    @Test func termsRoundTripAndRejectASitterWithoutDates() throws {
        let sitter = MembershipTerms.petSitter(.starting(today), grants: [.editTasks])
        let data = try JSONEncoder().encode(sitter)
        #expect(try JSONDecoder().decode(MembershipTerms.self, from: data) == sitter)

        let broken = #"{"role":"pet_sitter","access":{"kind":"always"},"notifications":{"completionAlerts":false,"photoFrequency":"daily","checkInOut":false},"grants":[]}"#
        #expect(throws: MembershipTerms.DecodingFailure.petSitterWithoutWindow) {
            try JSONDecoder().decode(MembershipTerms.self, from: Data(broken.utf8))
        }
    }

    // MARK: Access windows

    @Test func petSitterSeesInstructionsDuringEarlyAccess() {
        // Starts in 5 days, 3 days of early access, ends in 8.
        let sitter = member(.petSitter, start: 5, end: 8, early: 3).terms
        #expect(!sitter.canView(on: today.adding(days: 1)))
        #expect(sitter.canView(on: today.adding(days: 2)))
        #expect(!sitter.isActive(on: today.adding(days: 4)), "Early access is read-only")
        #expect(sitter.isActive(on: today.adding(days: 5)))
        #expect(sitter.isActive(on: today.adding(days: 8)))
        #expect(!sitter.canView(on: today.adding(days: 9)))
        #expect(!sitter.isActive(on: today.adding(days: 9)))
    }

    @Test func otherRolesAlwaysHaveAccess() {
        for role in [Role.admin, .coOwner, .regularSitter] {
            #expect(member(role).terms.isActive(on: today.adding(days: 400)))
        }
    }

    @Test func accessStatus() {
        #expect(member(.coOwner).terms.accessStatus(on: today) == .active)
        #expect(member(.petSitter, start: 1, end: 3).terms.accessStatus(on: today) == .upcoming)
        #expect(member(.petSitter, start: -1, end: 3).terms.accessStatus(on: today) == .active)
        #expect(member(.petSitter, start: -5, end: -1).terms.accessStatus(on: today) == .ended)
    }

    // MARK: Invitations

    @Test func acceptingAnInviteCopiesItsTerms() {
        let terms = MembershipTerms.petSitter(.starting(today), notifications: .init(completionAlerts: true))
        let invite = Invitation(petID: pet, code: "FX7K2Q", name: "Andrew", terms: terms)
        #expect(invite.isOpen)
        let andrew = UserID()
        let (accepted, member) = invite.accept(by: andrew, at: Date())
        #expect(!accepted.isOpen)
        #expect(accepted.acceptedBy == andrew)
        #expect(member.userID == andrew)
        #expect(member.petID == pet)
        #expect(member.terms == terms)

        var revoked = invite
        revoked.revokedAt = Date()
        #expect(!revoked.isOpen)
    }

    // MARK: Permissions

    /// The PRD's role table, for someone inside their access window.
    @Test(arguments: [
        (Role.admin, [TeamAction.view, .log, .nudge, .editPet, .editTasks, .manageTeam, .deletePet, .transferAdmin]),
        (Role.coOwner, [.view, .log, .nudge, .editPet, .editTasks, .manageTeam, .leaveTeam]),
        (Role.regularSitter, [.view, .log, .leaveTeam]),
        (Role.petSitter, [.view, .log, .leaveTeam]),
    ])
    func roleTable(role: Role, allowed: [TeamAction]) {
        let m = member(role, start: -1, end: 1)
        for action in TeamAction.allCases {
            #expect(m.can(action, on: today) == allowed.contains(action), "\(role) \(action)")
        }
    }

    @Test func petSitterOutsideTheWindowCanOnlyLeave() {
        let m = member(.petSitter, start: 5, end: 8)
        for action in TeamAction.allCases {
            #expect(m.can(action, on: today) == (action == .leaveTeam), "\(action)")
        }
    }

    @Test func taskEditingCanBeGrantedToASitter() {
        #expect(member(.regularSitter, grants: [.editTasks]).can(.editTasks, on: today))
        #expect(!member(.regularSitter, grants: [.editTasks]).can(.editPet, on: today))
        #expect(!member(.regularSitter, grants: []).can(.editTasks, on: today))
        #expect(!member(.petSitter, start: 3, end: 4, grants: [.editTasks]).can(.editTasks, on: today))
    }

    @Test func rolesUseDatabaseNames() {
        #expect(Role.allCases.map(\.rawValue) == ["admin", "co_owner", "sitter", "pet_sitter"])
        #expect(Role.admin.isOwner && Role.coOwner.isOwner)
        #expect(!Role.regularSitter.isOwner && !Role.petSitter.isOwner)
        #expect(!Role.invitable.contains(.admin))
    }

    // MARK: Team rules

    @Test func teamNeedsExactlyOneAdmin() {
        let admin = member(.admin), coOwner = member(.coOwner)
        #expect(TeamRules.problems(in: [admin, coOwner]).isEmpty)
        #expect(TeamRules.problems(in: [coOwner]) == [.noAdmin])
        #expect(TeamRules.problems(in: [admin, member(.admin)]) == [.severalAdmins])
    }

    @Test func eachPersonAtMostOnce() {
        let admin = member(.admin)
        var twin = member(.regularSitter)
        twin.userID = admin.userID
        #expect(TeamRules.problems(in: [admin, twin]) == [.duplicateUser(admin.userID)])
    }

    @Test func transferAdminSwapsRolesWithACoOwner() throws {
        let admin = member(.admin), coOwner = member(.coOwner), sitter = member(.regularSitter)
        #expect(TeamRules.transferAdmin(in: [admin, sitter], to: sitter.id) == nil, "Only to a co-owner")
        let changed = try #require(TeamRules.transferAdmin(in: [admin, coOwner, sitter], to: coOwner.id))
        let team = [sitter] + changed
        #expect(team.first { $0.id == admin.id }?.role == .coOwner)
        #expect(team.first { $0.id == coOwner.id }?.role == .admin)
        #expect(TeamRules.problems(in: team).isEmpty)
    }

    // MARK: On duty

    @Test func activePetSitterIsOnDuty() {
        let admin = member(.admin), coOwner = member(.coOwner)
        let sitter = member(.petSitter, start: -1, end: 2)
        let regular = member(.regularSitter)
        let team = [coOwner, regular, sitter, admin]
        #expect(OnDuty.team(team, on: today).map(\.id) == [sitter.id])
        // After the sitter's last day the owners are back on duty, admin first.
        #expect(OnDuty.team(team, on: today.adding(days: 3)).map(\.id) == [admin.id, coOwner.id])
    }

    @Test func regularSittersAreNeverOnDuty() {
        let admin = member(.admin)
        #expect(OnDuty.team([member(.regularSitter), admin], on: today).map(\.id) == [admin.id])
    }

    @Test func whoeverClaimedIsOnDuty() throws {
        let admin = member(.admin), sitter = member(.petSitter), regular = member(.regularSitter)
        var occurrence = slot(due: Date())
        #expect(OnDuty.members(for: occurrence, team: [admin, sitter, regular], on: today).map(\.id) == [sitter.id])
        try occurrence.claim(by: regular.id, at: Date())
        #expect(OnDuty.members(for: occurrence, team: [admin, sitter, regular], on: today).map(\.id) == [regular.id])
        #expect(OnDuty.members(for: nil, team: [admin], on: today).map(\.id) == [admin.id])
    }

    @Test func memberRoundTrips() throws {
        let m = member(.petSitter, start: -1, end: 3, early: 2)
        #expect(try JSONDecoder().decode(CareTeamMember.self, from: JSONEncoder().encode(m)) == m)
    }
}
