import Foundation
import Testing
@testable import PetCareDomain

@Suite("Care team")
struct TeamTests {
    let pet = PetID()
    let today = LocalDate(year: 2026, month: 11, day: 30)

    func member(_ role: Role, pending: Bool = false, start: Int? = nil, end: Int? = nil,
                early: Int = 0, canEditTasks: Bool = false) -> CareTeamMember {
        CareTeamMember(petID: pet, userID: pending ? nil : UserID(), name: "\(role)", role: role,
                       status: pending ? .invited : .joined,
                       accessStart: start.map { today.adding(days: $0) },
                       accessEnd: end.map { today.adding(days: $0) },
                       earlyAccessDays: early, canEditTasks: canEditTasks)
    }

    // MARK: Access windows

    @Test func petSitterSeesInstructionsDuringEarlyAccess() {
        // Starts in 5 days, 3 days of early access, ends in 8.
        let sitter = member(.petSitter, start: 5, end: 8, early: 3)
        #expect(!sitter.canView(on: today.adding(days: 1)))
        #expect(sitter.canView(on: today.adding(days: 2)))
        #expect(!sitter.isActive(on: today.adding(days: 4)), "Early access is read-only")
        #expect(sitter.isActive(on: today.adding(days: 5)))
        #expect(sitter.isActive(on: today.adding(days: 8)))
        #expect(!sitter.canView(on: today.adding(days: 9)))
        #expect(!sitter.isActive(on: today.adding(days: 9)))
    }

    @Test func petSitterWithoutDatesHasNoAccess() {
        let sitter = member(.petSitter)
        #expect(!sitter.canView(on: today))
        #expect(!sitter.isActive(on: today))
    }

    @Test func otherRolesAlwaysHaveAccessOncePending() {
        for role in [Role.admin, .coOwner, .regularSitter] {
            #expect(member(role).isActive(on: today.adding(days: 400)))
            #expect(!member(role, pending: true).canView(on: today))
        }
    }

    @Test func accessStatus() {
        #expect(member(.regularSitter, pending: true).accessStatus(on: today) == .pending)
        #expect(member(.coOwner).accessStatus(on: today) == .active)
        #expect(member(.petSitter, start: 1, end: 3).accessStatus(on: today) == .upcoming)
        #expect(member(.petSitter, start: -1, end: 3).accessStatus(on: today) == .active)
        #expect(member(.petSitter, start: -5, end: -1).accessStatus(on: today) == .ended)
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
        #expect(member(.regularSitter, canEditTasks: true).can(.editTasks, on: today))
        #expect(!member(.regularSitter, canEditTasks: true).can(.editPet, on: today))
        #expect(!member(.petSitter, start: 3, end: 4, canEditTasks: true).can(.editTasks, on: today))
    }

    @Test func pendingInviteCanDoNothing() {
        for action in TeamAction.allCases {
            #expect(!member(.coOwner, pending: true).can(action, on: today), "\(action)")
        }
    }

    @Test func rolesUseDatabaseNames() throws {
        #expect(Role.allCases.map(\.rawValue) == ["admin", "full", "view_only", "temporary"])
        #expect(Role.admin.isOwner && Role.coOwner.isOwner)
        #expect(!Role.regularSitter.isOwner && !Role.petSitter.isOwner)
        #expect(!Role.invitable.contains(.admin))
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

    @Test func regularSittersAndPendingInvitesAreNeverOnDuty() {
        let admin = member(.admin)
        let team = [member(.regularSitter), member(.petSitter, pending: true, start: -1, end: 1), admin]
        #expect(OnDuty.team(team, on: today).map(\.id) == [admin.id])
    }

    @Test func whoeverClaimedIsOnDuty() throws {
        let admin = member(.admin), sitter = member(.petSitter, start: 0, end: 0), regular = member(.regularSitter)
        var occurrence = TaskOccurrence(taskID: TaskID(), due: Date())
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
