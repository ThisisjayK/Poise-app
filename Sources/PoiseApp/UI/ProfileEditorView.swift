import AppKit
import PoiseCore
import SwiftUI

@MainActor
private final class ProfileEditorModel: ObservableObject {
    @Published var draft: CandidateProfile
    @Published var savedBanner: String?

    init(profile: CandidateProfile) {
        self.draft = profile
    }
}

public struct ProfileEditorView: View {
    @ObservedObject public var controller: TeleprompterController
    @StateObject private var model: ProfileEditorModel

    public init(controller: TeleprompterController) {
        self.controller = controller
        _model = StateObject(wrappedValue: ProfileEditorModel(profile: controller.profile))
    }

    public var body: some View {
        VStack(spacing: 0) {
            headerBar
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    identitySection
                    narrativeSection
                    storiesSection
                    projectsSection
                }
                .padding(20)
            }
        }
        .frame(minWidth: 760, minHeight: 640)
        .onDisappear {
            controller.saveProfile(model.draft)
        }
    }

    private var headerBar: some View {
        HStack(spacing: 12) {
            PoiseLogoMark(size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text("Personal PM Profile & Story Bank")
                    .font(.headline)
                Text("Poise pulls your real metrics, STAR+L stories, and company notes into live cues.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let savedBanner = model.savedBanner {
                Label(savedBanner, systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.green)
            }
            Button("Reveal profile.md") {
                controller.saveProfile(model.draft)
                NSWorkspace.shared.activateFileViewerSelecting([controller.store.profileMarkdownURL])
            }
            Button("Reset Template") {
                model.draft = .starterTemplate
            }
            Button("Save Profile") {
                controller.saveProfile(model.draft)
                model.savedBanner = "Saved"
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
        .background(VisualEffectSurface(material: .headerView, blendingMode: .withinWindow, darkAppearance: false))
    }

    private var identitySection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    SettingsBadgeIcon("person.fill")
                    Text("Candidate Overview")
                        .font(.subheadline.weight(.semibold))
                }
                HStack(spacing: 12) {
                    labeledField("Full Name", text: $model.draft.fullName)
                    labeledField("Target Role", text: $model.draft.targetRole)
                }
                HStack(spacing: 12) {
                    labeledField("Headline", text: $model.draft.headline)
                    labeledField("Target Company", text: $model.draft.targetCompany)
                }
                labeledField("Skills & Tools", text: $model.draft.skillsAndTools)
                labeledEditor("Resume Highlights (bullets with metrics)", text: $model.draft.resumeHighlights, height: 100)
            }
            .padding(10)
        }
    }

    private var narrativeSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    SettingsBadgeIcon("building.2.fill")
                    Text("Why PM & Target Company Brief")
                        .font(.subheadline.weight(.semibold))
                }
                labeledEditor("Why Product Management", text: $model.draft.whyPM, height: 70)
                labeledEditor("Why This Company", text: $model.draft.whyThisCompany, height: 70)
                labeledEditor("Company Brief (products, monetization, recent launches)", text: $model.draft.companyBrief, height: 80)
                labeledEditor("Additional Context (education, strengths, work auth, voice, interests)", text: $model.draft.additionalContext, height: 90)
                labeledEditor("Never-Say Guardrails (hard rules and off-limit claims/numbers)", text: $model.draft.guardrails, height: 90)
            }
            .padding(10)
        }
    }

    private var storiesSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    SettingsBadgeIcon("star.fill")
                    Text("STAR+L Story Bank (\(model.draft.stories.count))")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Button("+ Add Story") {
                        model.draft.stories.append(
                            STARStory(
                                title: "New PM Story",
                                themes: [.ownership],
                                situation: "",
                                task: "",
                                action: "",
                                result: "",
                                learning: "",
                                keyMetrics: []
                            )
                        )
                    }
                }

                ForEach($model.draft.stories) { $story in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            TextField("Story Title", text: $story.title)
                                .textFieldStyle(.roundedBorder)
                                .font(.subheadline.weight(.semibold))
                            Button(role: .destructive) {
                                model.draft.stories.removeAll { $0.id == story.id }
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.borderless)
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(StoryTheme.allCases) { theme in
                                    let active = story.themes.contains(theme)
                                    Button(theme.rawValue) {
                                        if active {
                                            story.themes.removeAll { $0 == theme }
                                        } else {
                                            story.themes.append(theme)
                                        }
                                    }
                                    .font(.caption)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 3.5)
                                    .background(active ? Brand.primary.opacity(0.28) : Color.primary.opacity(0.08), in: Capsule())
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        labeledField(
                            "Key Metrics (comma-separated)",
                            text: Binding(
                                get: { story.keyMetrics.joined(separator: ", ") },
                                set: { story.keyMetrics = $0.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }
                            )
                        )
                        HStack(alignment: .top, spacing: 12) {
                            labeledEditor("Situation & Task", text: $story.situation, height: 58)
                            labeledEditor("Your Specific Action (I, not we)", text: $story.action, height: 58)
                        }
                        HStack(alignment: .top, spacing: 12) {
                            labeledEditor("Quantified Result", text: $story.result, height: 54)
                            labeledEditor("Reflection / Learning", text: $story.learning, height: 54)
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.primary.opacity(0.04))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(Color.primary.opacity(0.09), lineWidth: 0.5)
                            )
                    )
                }
            }
            .padding(10)
        }
    }

    private var projectsSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    SettingsBadgeIcon("shippingbox.fill")
                    Text("Product Case Studies & Projects (\(model.draft.projects.count))")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Button("+ Add Project") {
                        model.draft.projects.append(
                            ProductProject(
                                name: "New Product Project",
                                role: "PM",
                                problem: "",
                                targetPersona: "",
                                solutionAndTradeoffs: "",
                                metricsAndImpact: ""
                            )
                        )
                    }
                }

                ForEach($model.draft.projects) { $project in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            TextField("Project Name", text: $project.name)
                                .textFieldStyle(.roundedBorder)
                            TextField("Your Role", text: $project.role)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 180)
                            Button(role: .destructive) {
                                model.draft.projects.removeAll { $0.id == project.id }
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.borderless)
                        }
                        labeledField("Target Persona", text: $project.targetPersona)
                        labeledEditor("Problem & User Friction", text: $project.problem, height: 52)
                        labeledEditor("Solution & Tradeoffs", text: $project.solutionAndTradeoffs, height: 52)
                        labeledField("Metrics & Impact", text: $project.metricsAndImpact)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.primary.opacity(0.04))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(Color.primary.opacity(0.09), lineWidth: 0.5)
                            )
                    )
                }
            }
            .padding(10)
        }
    }

    private func labeledField(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            TextField("", text: text)
                .textFieldStyle(.roundedBorder)
        }
    }

    private func labeledEditor(_ title: String, text: Binding<String>, height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            TextEditor(text: text)
                .font(.system(size: 12))
                .frame(height: height)
                .padding(5)
                .background(Color(nsColor: .textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Color.primary.opacity(0.16), lineWidth: 0.5))
        }
    }
}
