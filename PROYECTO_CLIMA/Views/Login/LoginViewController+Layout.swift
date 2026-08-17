import UIKit

extension LoginViewController {

    func setupUI() {

        view.backgroundColor = UIColor(
            red: 0.27,
            green: 0.34,
            blue: 0.95,
            alpha: 1
        )

        ui.scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(ui.scrollView)

        ui.contentView.translatesAutoresizingMaskIntoConstraints = false
        ui.scrollView.addSubview(ui.contentView)

        [
            ui.logoImageView,
            ui.appTitleLabel,
            ui.appSubtitleLabel,
            ui.cardView
        ].forEach {

            $0.translatesAutoresizingMaskIntoConstraints = false
            ui.contentView.addSubview($0)
        }

        let formStack = UIStackView(
            arrangedSubviews: [
                ui.loginTitleLabel,
                ui.loginSubtitleLabel,
                ui.emailTitleLabel,
                ui.emailTextField,
                ui.passwordTitleLabel,
                ui.passwordTextField,
                ui.loginButton
            ]
        )

        formStack.axis = .vertical
        formStack.spacing = 12

        formStack.setCustomSpacing(
            6,
            after: ui.loginTitleLabel
        )

        formStack.setCustomSpacing(
            24,
            after: ui.loginSubtitleLabel
        )

        formStack.setCustomSpacing(
            6,
            after: ui.emailTitleLabel
        )

        formStack.setCustomSpacing(
            18,
            after: ui.emailTextField
        )

        formStack.setCustomSpacing(
            6,
            after: ui.passwordTitleLabel
        )

        formStack.setCustomSpacing(
            24,
            after: ui.passwordTextField
        )

        formStack.translatesAutoresizingMaskIntoConstraints = false
        ui.cardView.addSubview(formStack)

        ui.activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        ui.loginButton.addSubview(ui.activityIndicator)

        NSLayoutConstraint.activate([

            // MARK: ScrollView

            ui.scrollView.topAnchor.constraint(
                equalTo: view.topAnchor
            ),

            ui.scrollView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),

            ui.scrollView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),

            ui.scrollView.bottomAnchor.constraint(
                equalTo: view.bottomAnchor
            ),


            // MARK: ContentView

            ui.contentView.topAnchor.constraint(
                equalTo: ui.scrollView.contentLayoutGuide.topAnchor
            ),

            ui.contentView.leadingAnchor.constraint(
                equalTo: ui.scrollView.contentLayoutGuide.leadingAnchor
            ),

            ui.contentView.trailingAnchor.constraint(
                equalTo: ui.scrollView.contentLayoutGuide.trailingAnchor
            ),

            ui.contentView.bottomAnchor.constraint(
                equalTo: ui.scrollView.contentLayoutGuide.bottomAnchor
            ),

            ui.contentView.widthAnchor.constraint(
                equalTo: ui.scrollView.frameLayoutGuide.widthAnchor
            ),


            // MARK: Logo

            ui.logoImageView.topAnchor.constraint(
                equalTo: ui.contentView.safeAreaLayoutGuide.topAnchor,
                constant: 34
            ),

            ui.logoImageView.centerXAnchor.constraint(
                equalTo: ui.contentView.centerXAnchor
            ),

            ui.logoImageView.widthAnchor.constraint(
                equalToConstant: 82
            ),

            ui.logoImageView.heightAnchor.constraint(
                equalToConstant: 82
            ),


            // MARK: Título

            ui.appTitleLabel.topAnchor.constraint(
                equalTo: ui.logoImageView.bottomAnchor,
                constant: 10
            ),

            ui.appTitleLabel.leadingAnchor.constraint(
                equalTo: ui.contentView.leadingAnchor,
                constant: 24
            ),

            ui.appTitleLabel.trailingAnchor.constraint(
                equalTo: ui.contentView.trailingAnchor,
                constant: -24
            ),


            // MARK: Subtítulo

            ui.appSubtitleLabel.topAnchor.constraint(
                equalTo: ui.appTitleLabel.bottomAnchor,
                constant: 5
            ),

            ui.appSubtitleLabel.leadingAnchor.constraint(
                equalTo: ui.contentView.leadingAnchor,
                constant: 24
            ),

            ui.appSubtitleLabel.trailingAnchor.constraint(
                equalTo: ui.contentView.trailingAnchor,
                constant: -24
            ),


            // MARK: Card

            ui.cardView.topAnchor.constraint(
                equalTo: ui.appSubtitleLabel.bottomAnchor,
                constant: 32
            ),

            ui.cardView.leadingAnchor.constraint(
                equalTo: ui.contentView.leadingAnchor
            ),

            ui.cardView.trailingAnchor.constraint(
                equalTo: ui.contentView.trailingAnchor
            ),

            ui.cardView.bottomAnchor.constraint(
                equalTo: ui.contentView.bottomAnchor
            ),

            ui.cardView.heightAnchor.constraint(
                greaterThanOrEqualToConstant: 560
            ),


            // MARK: Form

            formStack.topAnchor.constraint(
                equalTo: ui.cardView.topAnchor,
                constant: 32
            ),

            formStack.leadingAnchor.constraint(
                equalTo: ui.cardView.leadingAnchor,
                constant: 24
            ),

            formStack.trailingAnchor.constraint(
                equalTo: ui.cardView.trailingAnchor,
                constant: -24
            ),

            formStack.bottomAnchor.constraint(
                lessThanOrEqualTo: ui.cardView.safeAreaLayoutGuide.bottomAnchor,
                constant: -24
            ),


            // MARK: TextFields

            ui.emailTextField.heightAnchor.constraint(
                equalToConstant: 52
            ),

            ui.passwordTextField.heightAnchor.constraint(
                equalToConstant: 52
            ),


            // MARK: Activity Indicator

            ui.activityIndicator.centerYAnchor.constraint(
                equalTo: ui.loginButton.centerYAnchor
            ),

            ui.activityIndicator.trailingAnchor.constraint(
                equalTo: ui.loginButton.trailingAnchor,
                constant: -20
            )
        ])
    }
}
